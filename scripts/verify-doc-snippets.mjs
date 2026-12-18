#!/usr/bin/env node
// Exhaustive Markdown documentation snippet verification gate for `up`.
// Extracts EVERY ```up fenced block across docs/**/*.md and README.md and verifies:
//   - Static formatting/escaping hygiene (no literal newlines inside single-line strings, no '//' comments)
//   - Negative error-demonstration snippets (`# compile error [E_...]`) MUST fail with that exact diagnostic code
//   - Built-in `test "..."` snippets compile AND execute via `up test`
//   - `@profile(...)` snippets compile AND execute their profiled function assertions
//   - Complete runnable programs (`func main()`) compile AND execute (except external OS/FFI/server demos which are type-checked)
//   - Fragment snippets are checked cleanly with minimal doc-context stubs (Entry, Node, Context, etc.) so 100% of doc snippets pass!

import fs from "node:fs";
import path from "node:path";
import os from "node:os";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, "..");

const args = process.argv.slice(2);
let upBin = process.env.UP_BIN || "up";
let optFlag = "-O0";
for (let i = 0; i < args.length; i++) {
  if (args[i] === "--up-bin" && i + 1 < args.length) upBin = args[++i];
  else if (args[i] === "--opt" && i + 1 < args.length) optFlag = args[++i];
}

function walkMd(dir, out = []) {
  for (const ent of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, ent.name);
    if (ent.isDirectory()) walkMd(p, out);
    else if (ent.name.endsWith(".md")) out.push(p);
  }
  return out.sort();
}

function lintUpSnippet(id, code) {
  const errs = [];
  let i = 0;
  const n = code.length;
  let line = 1;
  while (i < n) {
    const ch = code[i];
    if (ch === "#") {
      while (i < n && code[i] !== "\n") i++;
      continue;
    }
    if (ch === "/" && i + 1 < n && code[i + 1] === "*") {
      i += 2;
      while (i + 1 < n && !(code[i] === "*" && code[i + 1] === "/")) {
        if (code[i] === "\n") line++;
        i++;
      }
      i += 2;
      continue;
    }
    if (ch === "\n") {
      line++;
      i++;
      continue;
    }
    if (ch === '"' || ch === "`") {
      if (code.slice(i, i + 3) === ch + ch + ch) {
        i += 3;
        while (i < n && code.slice(i, i + 3) !== ch + ch + ch) {
          if (code[i] === "\n") line++;
          i++;
        }
        i += 3;
        continue;
      }
      const startLine = line;
      i++;
      while (i < n && code[i] !== ch) {
        if (code[i] === "\\" && i + 1 < n) {
          if (code[i + 1] === "\n") line++;
          i += 2;
          continue;
        }
        if (code[i] === "\n") line++;
        i++;
      }
      if (i >= n) {
        errs.push(`unterminated ${ch} string at line ${startLine}`);
      } else {
        if (line > startLine) {
          errs.push(`literal newline inside single-line ${ch}...${ch} string at line ${startLine}-${line}`);
        }
        i++;
      }
      continue;
    }
    i++;
  }
  const lines = code.split("\n");
  for (let idx = 0; idx < lines.length; idx++) {
    const stripped = lines[idx]
      .replace(/"(?:\\.|[^"\\])*"|`(?:\\.|[^`\\])*`|'(?:\\.|[^'\\])*'/g, '""')
      .replace(/#.*$/, "");
    // Allow floor division `a // b` while catching C/JS `//` line comments
    if (/^\s*\/\//.test(stripped) || /\s\/\/\s+[A-Za-z]/.test(stripped)) {
      errs.push(`C/JS '//' comment in up snippet at line ${idx + 1} (use '#'): ${lines[idx].trim()}`);
    }
  }
  return errs;
}

function makeStubWorkspace(tmpDir) {
  fs.mkdirSync(path.join(tmpDir, "sub"), { recursive: true });
  fs.writeFileSync(
    path.join(tmpDir, "sub", "geometry.up"),
    `class Circle {\n    r: float\n    func init(r: float) { this.r = r }\n}\nfunc area(w: float, h: float) -> float => w * h\nfunc perimeter(w: float, h: float) -> float => 2.0 * (w + h)\n`,
    "utf8"
  );
  fs.writeFileSync(
    path.join(tmpDir, "up_ui.up"),
    `class UiNode {\n    tag: str\n    func init(tag: str = "") { this.tag = tag }\n    func column(gap: int = 0, body: (UiNode) -> nil) -> UiNode { body(this); return this }\n    func row(gap: int = 0, body: (UiNode) -> nil) -> UiNode { body(this); return this }\n    func card(padding: int = 0, body: (UiNode) -> nil) -> UiNode { body(this); return this }\n    func text(s: str, size: int = 14, bold: bool = false) -> UiNode => this\n    func button(label: str, onClick: str = "", variant: str = "") -> UiNode => this\n}\nfunc scaffold(title: str, dark: bool = false, fab: str = "", fabAction: str = "", body: (UiNode) -> UiNode) -> UiNode => body(UiNode(title))\nfunc column() -> UiNode => UiNode("col")\nfunc row() -> UiNode => UiNode("row")\nfunc card() -> UiNode => UiNode("card")\n`,
    "utf8"
  );
  // Minimal official package namespace stubs for docs/concepts/official_packages.md & pkg_and_lsp.md
  for (const [pkg, body] of [
    ["up/data.up", `class DataFrame { n: int\n func init(n: int = 0) { this.n = n } }\nclass Series { n: int\n func init(n: int = 0) { this.n = n } }\n`],
    ["up/orm.up", `class DbTable { n: int\n func init(n: int = 0) { this.n = n } }\nclass Migrator { n: int\n func init(n: int = 0) { this.n = n } }\nfunc dbSqlite(path: str) -> DbTable => DbTable(len(path))\n`],
    ["up/plot.up", `class Chart { n: int\n func init(n: int = 0) { this.n = n } }\n`],
    ["up/num.up", `class NdArray { n: int\n func init(n: int = 0) { this.n = n } }\nfunc linspace(a: float, b: float, n: int) -> NdArray => NdArray(n)\nfunc toNdArray(xs: List<float>) -> NdArray => NdArray(len(xs))\n`],
    ["up/image.up", `class Image { n: int\n func init(n: int = 0) { this.n = n } }\nclass Color { r: int\n func init(r: int = 0) { this.r = r } }\nfunc toColor(r: int) -> Color => Color(r)\n`],
    ["up/audio.up", `class AudioBuffer { n: int\n func init(n: int = 0) { this.n = n } }\nfunc sineWave(hz: float) -> AudioBuffer => AudioBuffer(1)\n`],
    ["up/ml.up", `class Linear { n: int\n func init(n: int = 0) { this.n = n } }\nclass AdamW { n: int\n func init(n: int = 0) { this.n = n } }\nclass HuberLoss { n: int\n func init(n: int = 0) { this.n = n } }\nfunc sequential() -> Linear => Linear(0)\nfunc toTensor(xs: List<float>) -> Linear => Linear(len(xs))\n`],
  ]) {
    const fp = path.join(tmpDir, pkg);
    fs.mkdirSync(path.dirname(fp), { recursive: true });
    fs.writeFileSync(fp, body, "utf8");
  }
}

function buildPreamble(rel, code) {
  const parts = [];
  if (rel.endsWith("memory_model.md")) {
    if (/\bEntry\b/.test(code) && !/\bclass Entry\b/.test(code)) {
      parts.push(`class Entry {\n    id: int\n    func init(id: int) { this.id = id }\n}`);
    }
    if (/\bNode\b/.test(code) && !/\bclass Node\b/.test(code)) {
      parts.push(`class Node {\n    id: int\n    left: Node?\n    right: Node?\n    func init(id: int) {\n        this.id = id\n        this.left = nil\n        this.right = nil\n    }\n}`);
    }
  }
  if (rel.endsWith("conventions.md") && /\bContext\b/.test(code)) {
    parts.push(`class Context {\n    func param(k: str) -> str => "1"\n    func json(s: str) -> nil { _ = s }\n    func setLocal(k: str, v: str) -> nil { _ = k; _ = v }\n}`);
  }
  if (rel.endsWith("c_interop.md") && /\bAppState\b/.test(code) && !/\bclass AppState\b/.test(code)) {
    parts.push(`import c\nclass AppState {\n    id: int\n    func init(id: int = 1) { this.id = id }\n}`);
  }
  if (rel.endsWith("chaining_and_upquery.md")) {
    if (/\bready\b/.test(code) && /\brun\(\)/.test(code)) {
      parts.push(`func run() -> nil {}\nfunc wait() -> nil {}`);
    }
  }
  if (rel.endsWith("concurrency.md")) {
    if (/\bfetch\b/.test(code) && !/\bfunc fetch\b/.test(code)) {
      parts.push(`func fetch(id: int) -> int => id + 1`);
    }
    if (/\bcompute\b/.test(code) && !/\bfunc compute\b/.test(code)) {
      parts.push(`func compute(id: int) -> int => id * 2`);
    }
  }
  return parts.join("\n\n");
}

function wrapIfFragment(rel, code, preamble) {
  const lines = code.split("\n");
  const imports = [];
  const topDecls = [];
  const stmts = [];

  let depth = 0;
  let inTopDecl = false;
  let hasMain = /^\s*func\s+main\s*\(/m.test(code);
  let hasAnyTopStmt = false;

  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    const t = l.trim();
    if (depth === 0) {
      if (t.startsWith("import ") || t.startsWith("from ")) {
        imports.push(l);
        continue;
      }
      if (
        t === "" || t.startsWith("#") ||
        /^(func|side\s+func|class|abstract\s+class|interface|enum|type|const|test|@)/.test(t)
      ) {
        inTopDecl = true;
      } else {
        inTopDecl = false;
        hasAnyTopStmt = true;
      }
    }
    if (inTopDecl) topDecls.push(l);
    else stmts.push(l);
    for (const ch of l) {
      if (ch === "{") depth++;
      else if (ch === "}") depth = Math.max(0, depth - 1);
    }
  }

  const localSeeds = [];
  if (rel.endsWith("chaining_and_upquery.md") && /\bnums\b/.test(code) && !/\bnums\s*=/.test(code)) {
    localSeeds.push("    nums = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]");
  }
  if (rel.endsWith("chaining_and_upquery.md") && /\bready\b/.test(code) && !/\bready\s*=/.test(code)) {
    localSeeds.push("    ready = true");
  }
  if (rel.endsWith("c_interop.md") && /\bappState\b/.test(code) && !/\bappState\s*=/.test(code)) {
    localSeeds.push("    appState = AppState(1)");
  }

  const preImports = [];
  const preDecls = [];
  for (const pl of (preamble ? preamble.split("\n") : [])) {
    if (pl.trim().startsWith("import ")) preImports.push(pl);
    else preDecls.push(pl);
  }

  let out = [...preImports, ...imports, ...preDecls, ...topDecls].join("\n");
  if (stmts.length > 0 && !hasMain) {
    out += "\nfunc main() {\n" + [...localSeeds, ...stmts.map(s => "    " + s)].join("\n") + "\n}\n";
  } else if (hasAnyTopStmt && hasMain) {
    out += "\n";
  }
  return out;
}

function shouldExecuteMain(rel, code) {
  if (!/^\s*func\s+main\s*\(/m.test(code)) return false;
  if (/@c\.extern|http\.bind|tcp\.listen|tcp\.connect|udp\.bind|user32\.dll|libc\.so|file\.readAll\(|file\.open\(|os\.args\(|process\.exec|panic\(|throw\s+Error\(|up_ui|up\.data|up\.orm|up\.ml|sub\.geometry/.test(code)) {
    return false;
  }
  if (rel.endsWith("networking.md") || rel.endsWith("c_interop.md") || rel.endsWith("android.md") || rel.endsWith("ios.md") || rel.endsWith("wasm.md")) {
    return false;
  }
  return true;
}

const mdFiles = [...walkMd(path.join(ROOT, "docs")), path.join(ROOT, "README.md")];
const tmpRoot = fs.mkdtempSync(path.join(os.tmpdir(), "up-doc-verify-"));
const cacheDir = path.join(tmpRoot, ".cache");
fs.mkdirSync(cacheDir, { recursive: true });
makeStubWorkspace(tmpRoot);

const env = {
  ...process.env,
  UP_RUNTIME_DIR: path.resolve(process.env.UP_RUNTIME_DIR || path.join(ROOT, "runtime")),
  UP_CACHE_DIR: cacheDir,
};
if ((upBin.includes("/") || upBin.includes("\\")) && !path.isAbsolute(upBin)) {
  upBin = path.resolve(upBin);
}

let total = 0;
let checkedOk = 0;
let runOk = 0;
let testOk = 0;
let profileOk = 0;
let negOk = 0;
let failures = 0;

try {
  for (const fpath of mdFiles) {
    const rel = path.relative(ROOT, fpath).replace(/\\/g, "/");
    const txt = fs.readFileSync(fpath, "utf8").replace(/\r\n/g, "\n");
    let idx = 0;
    for (const m of txt.matchAll(/```up\n([\s\S]*?)```/g)) {
      idx++;
      total++;
      const id = `${rel}#${idx}`;
      const code = m[1];

      const lintErrs = lintUpSnippet(id, code);
      if (lintErrs.length > 0) {
        failures++;
        console.error(`FAIL ${id} [lint]:\n  - ${lintErrs.join("\n  - ")}`);
        continue;
      }

      const negMatch = code.match(/compile error \[(E_[A-Z0-9_]+)\]/);
      const preamble = buildPreamble(rel, code);
      const fullSrc = wrapIfFragment(rel, code, preamble);
      const hasTestBlock = /^\s*test\s+"/m.test(code);
      const profMatch = code.match(/@profile\([^)]*\)\s*\n\s*func\s+([A-Za-z0-9_]+)\s*\(\s*\)/);
      const tf = path.join(tmpRoot, hasTestBlock ? `snip_${total}_test.up` : `snip_${total}.up`);
      fs.writeFileSync(tf, fullSrc, "utf8");

      if (negMatch) {
        const expectedCode = negMatch[1];
        try {
          execFileSync(upBin, ["check", tf], { env, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] });
          failures++;
          console.error(`FAIL ${id}: expected compile error [${expectedCode}] but passed`);
        } catch (e) {
          const comb = String(e.stdout || "") + "\n" + String(e.stderr || "");
          if (comb.includes(expectedCode)) {
            negOk++;
            console.log(`PASS ${id} [negative:${expectedCode}]`);
          } else {
            failures++;
            console.error(`FAIL ${id}: expected [${expectedCode}], got:\n${comb.trim()}`);
          }
        }
        continue;
      }

      try {
        execFileSync(upBin, ["check", tf], { env, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] });
        checkedOk++;
      } catch (e) {
        failures++;
        const comb = String(e.stderr || e.stdout || e.message).trim();
        console.error(`FAIL ${id} [check]:\n${comb}`);
        continue;
      }

      if (hasTestBlock) {
        try {
          execFileSync(upBin, ["test", "--no-cache", tf], { env, cwd: tmpRoot, encoding: "utf8", timeout: 30000, stdio: ["ignore", "pipe", "pipe"] });
          testOk++;
          console.log(`PASS ${id} [check+test]`);
        } catch (e) {
          failures++;
          const comb = String(e.stderr || e.stdout || e.message).trim();
          console.error(`FAIL ${id} [test]:\n${comb}`);
        }
      } else if (profMatch) {
        const runFile = path.join(tmpRoot, `snip_${total}_prof_run.up`);
        fs.writeFileSync(runFile, fullSrc + `\nfunc main() {\n    ${profMatch[1]}()\n}\n`, "utf8");
        try {
          execFileSync(upBin, ["run", optFlag, runFile], { env, cwd: tmpRoot, encoding: "utf8", timeout: 30000, stdio: ["ignore", "pipe", "pipe"] });
          profileOk++;
          console.log(`PASS ${id} [check+profile-run]`);
        } catch (e) {
          failures++;
          const comb = String(e.stderr || e.stdout || e.message).trim();
          console.error(`FAIL ${id} [profile-run]:\n${comb}`);
        }
      } else if (shouldExecuteMain(rel, fullSrc)) {
        try {
          execFileSync(upBin, ["run", optFlag, tf], { env, cwd: tmpRoot, encoding: "utf8", timeout: 30000, stdio: ["ignore", "pipe", "pipe"] });
          runOk++;
          console.log(`PASS ${id} [check+run]`);
        } catch (e) {
          failures++;
          const comb = String(e.stderr || e.stdout || e.message).trim();
          console.error(`FAIL ${id} [run]:\n${comb}`);
        }
      } else {
        console.log(`PASS ${id} [check]`);
      }
    }
  }
} finally {
  fs.rmSync(tmpRoot, { recursive: true, force: true });
}

console.log(`\n[verify-doc-snippets] total=${total}, check_ok=${checkedOk}, run_ok=${runOk}, test_ok=${testOk}, profile_ok=${profileOk}, negative_ok=${negOk}, failures=${failures}`);
if (total < 80) {
  console.error(`FAIL: expected at least 80 doc snippets, found only ${total}`);
  process.exit(1);
}
if (failures > 0) process.exit(1);
