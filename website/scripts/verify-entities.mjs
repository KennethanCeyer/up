#!/usr/bin/env node
/**
 * Build-time HTML entity leak verifier for uplang.dev:
 *   1. Scans website/src/**\/*.upx for raw HTML entities that render literally in JSX/JS strings.
 *   2. Scans built website/dist/**\/*.html for double-escaped entities (&amp;amp;, &amp;lt;, etc.)
 *      and unrendered entity leaks inside JSON-LD / meta tags.
 *   3. Scans built website/dist/**\/*.js bundles for leaked literal HTML entities in user UI strings.
 */

import fs from "node:fs";
import path from "node:path";

const rootDir = path.resolve(path.dirname(new URL(import.meta.url).pathname), "..");
const srcDir = path.join(rootDir, "src");
const distDir = path.join(rootDir, "dist");

const NAMED_OR_NUM_ENTITY =
  /&(?:amp|lt|gt|quot|apos|nbsp|mdash|ndash|copy|rarr|larr|times|middot|hellip|#[0-9]+|#x[0-9a-fA-F]+);/g;
const DOUBLE_ESCAPED_ENTITY =
  /&amp;(?:amp|lt|gt|quot|apos|nbsp|mdash|ndash|copy|rarr|larr|times|middot|hellip|#[0-9]+|#x[0-9a-fA-F]+);/g;

function walk(dir, extFilter, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const ent of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, ent.name);
    if (ent.isDirectory()) {
      walk(full, extFilter, out);
    } else if (ent.isFile() && extFilter(ent.name)) {
      out.push(full);
    }
  }
  return out;
}

const failures = [];

// 1. Audit website/src/**/*.upx
const upxFiles = walk(srcDir, (n) => n.endsWith(".upx"));
for (const file of upxFiles) {
  const rel = path.relative(rootDir, file);
  const lines = fs.readFileSync(file, "utf8").split("\n");
  for (let i = 0; i < lines.length; i++) {
    const hits = lines[i].match(NAMED_OR_NUM_ENTITY);
    if (hits) {
      failures.push(`[src] ${rel}:${i + 1}: literal HTML entity ${hits.join(", ")} -> ${lines[i].trim().slice(0, 120)}`);
    }
  }
}

// 2. Audit built website/dist/**/*.html
const htmlFiles = walk(distDir, (n) => n.endsWith(".html"));
if (htmlFiles.length === 0) {
  failures.push("[dist] no built HTML files found under website/dist/ (run npm run build first)");
}
for (const file of htmlFiles) {
  const rel = path.relative(rootDir, file);
  const content = fs.readFileSync(file, "utf8");
  const dblHits = content.match(DOUBLE_ESCAPED_ENTITY);
  if (dblHits) {
    failures.push(`[html] ${rel}: double-escaped entity ${[...new Set(dblHits)].join(", ")}`);
  }
  const ldMatches = content.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g);
  for (const m of ldMatches) {
    const entHits = m[1].match(NAMED_OR_NUM_ENTITY);
    if (entHits) {
      failures.push(`[json-ld] ${rel}: HTML entity inside JSON-LD ${[...new Set(entHits)].join(", ")}`);
    }
  }
}

// 3. Audit built website/dist/**/*.js bundles
const jsFiles = walk(distDir, (n) => n.endsWith(".js"));
if (jsFiles.length === 0) {
  failures.push("[dist] no built JS bundle found under website/dist/");
}
// Allow known React/escapeHtml internal lookup strings (`"&amp;"`, `"&lt;"`, `"&gt;"`, `"&quot;"`, `"&#x27;"`, `"&#39;"`)
// only when they appear as standalone single-entity strings in an HTML escaper switch/map.
const REACT_ESCAPER_ONLY = /^["'](&(?:amp|lt|gt|quot|apos|#39|#x27);)["']$/;
const JS_STRING_RE = /"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'/g;

for (const file of jsFiles) {
  const rel = path.relative(rootDir, file);
  const content = fs.readFileSync(file, "utf8");
  let m;
  while ((m = JS_STRING_RE.exec(content)) !== null) {
    const lit = m[0];
    if (REACT_ESCAPER_ONLY.test(lit)) continue;
    const hits = lit.match(NAMED_OR_NUM_ENTITY);
    if (hits) {
      failures.push(`[js] ${rel}: literal HTML entity ${[...new Set(hits)].join(", ")} in bundle string ${lit.slice(0, 120)}`);
    }
  }
}

if (failures.length > 0) {
  console.error(`[verify-entities] FAIL: found ${failures.length} HTML entity issue(s):`);
  for (const f of failures.slice(0, 40)) {
    console.error("  - " + f);
  }
  process.exit(1);
}

console.log(
  `[verify-entities] PASS: 0 literal/double-escaped HTML entities across ${upxFiles.length} .upx, ${htmlFiles.length} .html, and ${jsFiles.length} .js files`
);
