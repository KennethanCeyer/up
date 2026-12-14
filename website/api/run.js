import { execFile } from "node:child_process";
import { randomUUID } from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { performance } from "node:perf_hooks";

const UPX_VM_RELEASE_URL =
  "https://github.com/KennethanCeyer/upx/releases/download/vm-v0.1.0/upx-vm-linux-x86_64";
const TMP_VM_BIN = "/tmp/upx-vm-0.1.0";
const MAX_CODE_BYTES = 16384;
const MIN_STEPS = 100;
const MAX_STEPS = 200000;
const DEFAULT_STEPS = 50000;
const EXEC_TIMEOUT_MS = 2500;
const MAX_BUFFER_BYTES = 64 * 1024;

let downloadInFlight = null;

function isExecutable(filePath) {
  if (!filePath) return false;
  try {
    fs.accessSync(filePath, fs.constants.X_OK);
    return true;
  } catch {
    return false;
  }
}

async function ensureUpxVmBinary() {
  const candidates = [
    process.env.UPX_VM_BIN,
    path.join(os.homedir(), ".local/bin/upx"),
    TMP_VM_BIN,
  ];

  for (const candidate of candidates) {
    if (isExecutable(candidate)) {
      return candidate;
    }
  }

  if (!downloadInFlight) {
    downloadInFlight = (async () => {
      if (isExecutable(TMP_VM_BIN)) {
        return TMP_VM_BIN;
      }
      const resp = await fetch(UPX_VM_RELEASE_URL, { redirect: "follow" });
      if (!resp.ok) {
        throw new Error(`Failed to fetch upx VM binary (${resp.status} ${resp.statusText})`);
      }
      const buf = Buffer.from(await resp.arrayBuffer());
      const tmpPath = `${TMP_VM_BIN}.${process.pid}`;
      try {
        fs.writeFileSync(tmpPath, buf, { mode: 0o755 });
        fs.chmodSync(tmpPath, 0o755);
        fs.renameSync(tmpPath, TMP_VM_BIN);
        fs.chmodSync(TMP_VM_BIN, 0o755);
      } catch (err) {
        try {
          fs.rmSync(tmpPath, { force: true });
        } catch {}
        if (!isExecutable(TMP_VM_BIN)) {
          throw err;
        }
      }
      return TMP_VM_BIN;
    })().finally(() => {
      downloadInFlight = null;
    });
  }

  return downloadInFlight;
}

function setCommonHeaders(res) {
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
}

function sendJson(res, statusCode, payload) {
  setCommonHeaders(res);
  res.statusCode = statusCode;
  res.end(JSON.stringify(payload));
}

async function readJsonBody(req) {
  if (req.body !== undefined && req.body !== null) {
    if (typeof req.body === "object" && !Buffer.isBuffer(req.body)) {
      return req.body;
    }
    const raw = Buffer.isBuffer(req.body) ? req.body.toString("utf8") : String(req.body);
    if (raw.trim() === "") return {};
    return JSON.parse(raw);
  }

  const chunks = [];
  let total = 0;
  for await (const chunk of req) {
    const buf = Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk);
    total += buf.length;
    if (total > MAX_CODE_BYTES * 4) {
      const err = new Error("Request body too large");
      err.statusCode = 413;
      throw err;
    }
    chunks.push(buf);
  }
  if (chunks.length === 0) return {};
  const text = Buffer.concat(chunks).toString("utf8").trim();
  if (!text) return {};
  return JSON.parse(text);
}

function sanitizeOutput(text, tmpFile) {
  if (!text) return "";
  return String(text).replaceAll(tmpFile, "main.up").replace(/\r?\n$/, "");
}

function runUpxProcess(binPath, args) {
  return new Promise((resolve) => {
    execFile(
      binPath,
      args,
      {
        timeout: EXEC_TIMEOUT_MS,
        maxBuffer: MAX_BUFFER_BYTES,
        encoding: "utf8",
        env: { PATH: "/usr/bin:/bin", HOME: "/tmp" },
      },
      (err, stdout, stderr) => {
        resolve({ err, stdout: stdout || "", stderr: stderr || "" });
      }
    );
  });
}

export default async function handler(req, res) {
  const method = (req.method || "GET").toUpperCase();

  if (method === "OPTIONS") {
    setCommonHeaders(res);
    res.statusCode = 204;
    res.end();
    return;
  }

  if (method !== "POST") {
    res.setHeader("Allow", "POST, OPTIONS");
    sendJson(res, 405, {
      ok: false,
      output: "",
      error: "Method not allowed; use POST /api/run",
      elapsedMs: 0,
      engine: "upx VM",
      sandboxed: true,
      maxSteps: DEFAULT_STEPS,
    });
    return;
  }

  let body;
  try {
    body = await readJsonBody(req);
  } catch (err) {
    const status = err && err.statusCode === 413 ? 413 : 400;
    sendJson(res, status, {
      ok: false,
      output: "",
      error: status === 413 ? "Request payload exceeds size limit" : "Invalid JSON request body",
      elapsedMs: 0,
      engine: "upx VM",
      sandboxed: true,
      maxSteps: DEFAULT_STEPS,
    });
    return;
  }

  const code = body && typeof body === "object" ? body.code : undefined;
  const rawSteps = body && typeof body === "object" ? Number(body.maxSteps) : NaN;
  const maxSteps = Number.isFinite(rawSteps)
    ? Math.min(MAX_STEPS, Math.max(MIN_STEPS, Math.trunc(rawSteps)))
    : DEFAULT_STEPS;

  if (typeof code !== "string" || code.trim().length === 0) {
    sendJson(res, 400, {
      ok: false,
      output: "",
      error: "Field 'code' must be a non-empty string",
      elapsedMs: 0,
      engine: "upx VM",
      sandboxed: true,
      maxSteps,
    });
    return;
  }

  if (Buffer.byteLength(code, "utf8") > MAX_CODE_BYTES) {
    sendJson(res, 413, {
      ok: false,
      output: "",
      error: `Source code exceeds ${MAX_CODE_BYTES} byte limit`,
      elapsedMs: 0,
      engine: "upx VM",
      sandboxed: true,
      maxSteps,
    });
    return;
  }

  let binPath;
  try {
    binPath = await ensureUpxVmBinary();
  } catch (err) {
    sendJson(res, 503, {
      ok: false,
      output: "",
      error: err && err.message ? err.message : "Failed to initialize upx VM binary",
      elapsedMs: 0,
      engine: "upx VM",
      sandboxed: true,
      maxSteps,
    });
    return;
  }

  const tmpFile = path.join("/tmp", `upx-run-${randomUUID()}.up`);
  const start = performance.now();

  try {
    fs.writeFileSync(tmpFile, code, { encoding: "utf8", mode: 0o600 });
    const { err, stdout, stderr } = await runUpxProcess(binPath, [
      "run",
      "--sandbox",
      "--max-steps",
      String(maxSteps),
      tmpFile,
    ]);
    const elapsedMs = Math.max(0.01, Math.round((performance.now() - start) * 100) / 100);
    const cleanStdout = sanitizeOutput(stdout, tmpFile);
    const cleanStderr = sanitizeOutput(stderr, tmpFile);

    if (!err) {
      sendJson(res, 200, {
        ok: true,
        output: cleanStdout || "(completed with no output)",
        error: "",
        elapsedMs,
        engine: "upx VM",
        sandboxed: true,
        maxSteps,
      });
      return;
    }

    let errorMessage = cleanStderr;
    if (!errorMessage) {
      if (err.killed || err.signal === "SIGTERM") {
        errorMessage = `Execution timed out (${EXEC_TIMEOUT_MS} ms limit)`;
      } else if (err.code === "ERR_CHILD_PROCESS_STDIO_MAXBUFFER") {
        errorMessage = "Output exceeded 64 KB buffer limit";
      } else if (cleanStdout) {
        errorMessage = cleanStdout;
      } else {
        errorMessage = err.message || "upx VM exited with a non-zero status";
      }
    }

    sendJson(res, 200, {
      ok: false,
      output: cleanStderr ? cleanStdout : "",
      error: errorMessage,
      elapsedMs,
      engine: "upx VM",
      sandboxed: true,
      maxSteps,
    });
  } finally {
    try {
      fs.rmSync(tmpFile, { force: true });
    } catch {}
  }
}
