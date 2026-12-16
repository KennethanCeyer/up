#!/usr/bin/env node
// Exhaustive runnable snippet regression gate for uplang.dev.
// Extracts EVERY runnable code snippet across docs, API reference, Playground presets,
// and HomePage hero tabs, and executes them against the browser runner (website/.ssr/lib/upRunner.js),
// optionally against a native upx binary (both JIT and --no-jit VM), and optionally against /api/run.

import fs from "node:fs";
import path from "node:path";
import os from "node:os";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, "..");

const args = process.argv.slice(2);
let upxBin = process.env.UPX_BIN || "";
let liveApi = process.env.UPX_LIVE_API || "";

for (let i = 0; i < args.length; i++) {
  if (args[i] === "--upx-bin" && i + 1 < args.length) {
    upxBin = args[++i];
  } else if (args[i] === "--live-api" && i + 1 < args.length) {
    liveApi = args[++i];
  }
}

const ssrDir = path.join(ROOT, "website", ".ssr");
if (!fs.existsSync(path.join(ssrDir, "lib", "upRunner.js"))) {
  console.error("ERROR: website/.ssr/lib/upRunner.js not found. Run `cd website && npm run build` first.");
  process.exit(1);
}

const { runUpInBrowser } = await import(path.join(ssrDir, "lib", "upRunner.js"));
const { DOC_CHAPTERS } = await import(path.join(ssrDir, "data", "docs.js"));
const { UP_REF_MODULES } = await import(path.join(ssrDir, "data", "reference.js"));
const { PLAYGROUND_PRESETS } = await import(path.join(ssrDir, "data", "presets.js"));

function collectSnippets() {
  const list = [];

  for (const ch of DOC_CHAPTERS) {
    for (const sec of ch.sections) {
      if (sec.code && sec.runnable) {
        list.push({
          id: `docs/${ch.slug}#${sec.id}`,
          code: sec.code,
          maxSteps: 50000,
        });
      }
    }
  }

  for (const mod of UP_REF_MODULES) {
    for (const sym of mod.symbols) {
      if (sym.example && sym.runnable !== false) {
        list.push({
          id: `reference/${mod.slug}#${sym.name}`,
          code: sym.example,
          maxSteps: 50000,
        });
      }
    }
  }

  for (const p of PLAYGROUND_PRESETS) {
    list.push({
      id: `presets/${p.id}`,
      code: p.code,
      maxSteps: 50000,
    });
  }

  const homePath = path.join(ROOT, "website", "src", "pages", "HomePage.upx");
  const homeSrc = fs.readFileSync(homePath, "utf8");
  const heroMatch = homeSrc.match(/const HERO_TABS = \[([\s\S]*?)\n\]/);
  if (!heroMatch) {
    throw new Error("Could not parse HERO_TABS from website/src/pages/HomePage.upx");
  }
  const heroTabs = Function(`"use strict"; return [${heroMatch[1]}];`)();
  for (const t of heroTabs) {
    list.push({
      id: `home/hero#${t.id}`,
      code: t.code,
      maxSteps: 50000,
    });
  }

  return list;
}

function runNative(binPath, code, { maxSteps, noJit }) {
  const tmpFile = path.join(os.tmpdir(), `up-verify-${process.pid}-${Math.random().toString(36).slice(2)}.up`);
  fs.writeFileSync(tmpFile, code, "utf8");
  const cliArgs = ["run", "--sandbox", "--max-steps", String(maxSteps)];
  if (noJit) cliArgs.push("--no-jit");
  cliArgs.push(tmpFile);
  try {
    const out = execFileSync(binPath, cliArgs, {
      encoding: "utf8",
      timeout: 10000,
      stdio: ["ignore", "pipe", "pipe"],
    });
    return { ok: true, output: out.trim(), error: "" };
  } catch (e) {
    const stderr = String(e.stderr || e.message || "").trim();
    const stdout = String(e.stdout || "").trim();
    return { ok: false, output: stdout, error: stderr };
  } finally {
    try { fs.rmSync(tmpFile, { force: true }); } catch {}
  }
}

async function runLive(apiUrl, code, { maxSteps }) {
  const resp = await fetch(apiUrl, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ code, maxSteps }),
  });
  const data = await resp.json();
  return {
    ok: !!data.ok,
    output: String(data.output || "").trim(),
    error: String(data.error || "").trim(),
  };
}

function checkRes(label, res) {
  if (!res.ok) return `${label}: FAILED with error=${JSON.stringify(res.error)}`;
  if (!res.output || res.output === "(completed with no output)") {
    return `${label}: produced no output`;
  }
  return null;
}

const snippets = collectSnippets();
console.log(`[verify-snippets] checking ${snippets.length} runnable snippet(s) on uplang.dev...`);

let failures = 0;

for (const s of snippets) {
  const errs = [];

  const webRes = runUpInBrowser(s.code);
  const webErr = checkRes("browser", webRes);
  if (webErr) errs.push(webErr);

  let natOut = null;
  if (upxBin) {
    const jitRes = runNative(upxBin, s.code, { maxSteps: s.maxSteps, noJit: false });
    const jitErr = checkRes("native-jit", jitRes);
    if (jitErr) errs.push(jitErr);

    const vmRes = runNative(upxBin, s.code, { maxSteps: s.maxSteps, noJit: true });
    const vmErr = checkRes("native-vm", vmRes);
    if (vmErr) errs.push(vmErr);

    if (jitRes.ok && vmRes.ok && jitRes.output !== vmRes.output) {
      errs.push(`native JIT vs VM mismatch: ${JSON.stringify(jitRes.output)} vs ${JSON.stringify(vmRes.output)}`);
    }
    natOut = jitRes.output;
  }

  if (liveApi) {
    const liveRes = await runLive(liveApi, s.code, { maxSteps: s.maxSteps });
    const liveErr = checkRes("live-api", liveRes);
    if (liveErr) errs.push(liveErr);
  }

  if (errs.length > 0) {
    failures++;
    console.error(`FAIL ${s.id}`);
    for (const e of errs) console.error(`  - ${e}`);
  } else {
    console.log(`PASS ${s.id}: OK (${JSON.stringify((natOut ?? webRes.output).trim())})`);
  }
}

if (failures > 0) {
  console.error(`\n[verify-snippets] ${failures} snippet(s) failed.`);
  process.exit(1);
}

console.log(`\n[verify-snippets] ALL ${snippets.length} runnable snippet(s) passed.`);
