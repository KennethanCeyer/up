#!/usr/bin/env node
/**
 * Single Canonical Brand Asset Generator for up.
 *
 * Generates ALL brand surfaces from one canonical pictorial emblem geometry
 * and one Roboto Mono half-block wordmark so they never drift apart:
 *   1. README Light & Dark SVG logos: docs/assets/logo_light.svg, docs/assets/logo_dark.svg
 *      (plus standalone emblem sync: docs/logo.svg, docs/logo_light.svg, docs/logo_dark.svg)
 *   2. Website Header emblem component: website/src/components/UpMark.upx
 *   3. Adaptive Favicon & Touch Icons: website/public/favicon.svg, website/public/favicon-32x32.png, website/public/apple-touch-icon.png
 *   4. Open Graph / Twitter Card image (1200x630): website/public/og-image.png
 *
 * Usage:
 *   node scripts/gen-brand-assets.mjs
 */

import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(__dirname, "..");

// ---------------------------------------------------------------------------
// 1. Canonical Brand Specification (Single Source of Truth)
// ---------------------------------------------------------------------------

const PALETTE = {
  light: {
    bg: "#ffffff",
    primary: "#0a0a0a",
    secondary: "#6e6e6e",
    hairline: "#e5e5e5",
  },
  dark: {
    bg: "#000000",
    primary: "#ffffff",
    secondary: "#8c8c8c",
    hairline: "#262626",
  },
};

// Canonical 160x112 pictorial emblem silhouette (shared across up README, header, favicon, and OG card).
const EMBLEM = {
  viewBox: "0 0 160 112",
  width: 160,
  height: 112,
  path: "M80.00 110.20 C75.77 108.92 72.14 105.84 69.50 102.33 C69.22 96.58 74.02 91.11 73.79 85.28 C73.58 79.96 70.34 75.10 69.89 69.71 C68.95 72.60 69.64 76.32 70.03 79.40 C50.80 77.66 32.51 68.21 19.53 53.98 C6.89 40.11 -0.33 20.56 2.75 1.82 C7.57 12.27 15.21 21.27 24.47 28.16 C31.84 33.65 41.47 35.33 48.14 41.60 C54.73 47.78 61.34 56.27 71.12 56.25 C75.00 51.69 75.21 43.36 83.89 41.99 C86.36 41.60 90.04 40.38 90.20 44.08 C88.11 43.00 86.67 45.97 85.96 47.56 C84.59 50.59 87.68 56.95 88.88 56.25 C98.66 56.27 105.27 47.78 111.86 41.60 C118.53 35.33 128.16 33.65 135.53 28.16 C144.79 21.27 152.43 12.27 157.25 1.82 C160.33 20.56 153.11 40.11 140.47 53.98 C127.49 68.21 109.20 77.66 89.97 79.40 C90.36 76.32 91.05 72.60 90.11 69.71 C89.66 75.10 86.42 79.96 86.21 85.28 C85.98 91.11 90.78 96.58 90.50 102.33 C87.86 105.84 84.23 108.92 80.00 110.20 Z",
};

// Canonical 6-row half-block wordmark for "UP" (16 cols, Roboto Mono).
const WORDMARK_ROWS = [
  "██   ██  ██████▄",
  "██   ██  ██   ██",
  "██   ██  ██████▀",
  "██   ██  ██     ",
  "██   ██  ██     ",
  " ▀███▀   ██     ",
];

const OG_SUMMARY = "Compiled LLVM 18 systems language with scope memory and M:N concurrency.";
const SITE_HOST = "uplang.dev";

// ---------------------------------------------------------------------------
// 2. SVG & Component Builders
// ---------------------------------------------------------------------------

function buildReadmeLogoSvg(theme) {
  const c = PALETTE[theme];
  const width = 348;
  const height = 132;
  const fontSize = 15;
  const lineHeight = 14.625; // 0.975 * fontSize for seamless half-block fusion
  const startY = 34.5;
  const wordmarkX = 176;

  const textLines = WORDMARK_ROWS.map((row, idx) => {
    const y = (startY + idx * lineHeight).toFixed(3).replace(/\.?0+$/, "");
    return `  <text x="${wordmarkX}" y="${y}" class="g" fill="${c.primary}" xml:space="preserve">${row}</text>`;
  }).join("\n");

  // Emblem scaled 0.78x (124.8 x 87.36) and vertically centered: (132 - 87.36) / 2 = 22.32
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${width} ${height}" width="${width}" height="${height}" role="img" aria-label="up logo">
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Roboto+Mono:wght@400;500;700&amp;display=swap');
    .g { font-family: 'Roboto Mono', ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: ${fontSize}px; font-weight: 500; white-space: pre; }
  </style>
  <rect width="${width}" height="${height}" fill="${c.bg}" />
  <g transform="translate(26 22.32) scale(0.78)">
    <path fill="${c.primary}" d="${EMBLEM.path}" />
  </g>
${textLines}
</svg>
`;
}

function buildStandaloneEmblemSvg(theme) {
  if (theme === "adaptive") {
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${EMBLEM.viewBox}" fill="none" role="img" aria-label="up logo">
  <style>
    path { fill: ${PALETTE.light.primary}; }
    @media (prefers-color-scheme: dark) {
      path { fill: ${PALETTE.dark.primary}; }
    }
  </style>
  <path d="${EMBLEM.path}" />
</svg>
`;
  }
  const c = PALETTE[theme];
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${EMBLEM.viewBox}" fill="none" role="img" aria-label="up logo">
  <path fill="${c.primary}" d="${EMBLEM.path}" />
</svg>
`;
}

function buildFaviconSvg() {
  // Square 160x160 viewBox with canonical 160x112 emblem centered vertically (y = 24).
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 160" fill="none" role="img" aria-label="up">
  <style>
    .mark { fill: ${PALETTE.light.primary}; }
    @media (prefers-color-scheme: dark) {
      .mark { fill: ${PALETTE.dark.primary}; }
    }
  </style>
  <g transform="translate(0 24)">
    <path class="mark" d="${EMBLEM.path}" />
  </g>
</svg>
`;
}

function buildUpMarkUpx() {
  return `// Auto-generated by scripts/gen-brand-assets.mjs from the canonical up emblem geometry.
export func UpMark() {
    return <svg viewBox="${EMBLEM.viewBox}" width="28" height="20" fill="none" aria-hidden="true">
        <path fill="currentColor" d="${EMBLEM.path}" />
    </svg>
}
`;
}

function buildSquareIconHtml(size) {
  const c = PALETTE.dark;
  const targetW = size * 0.76;
  const scale = Number((targetW / EMBLEM.width).toFixed(5));
  const scaledW = EMBLEM.width * scale;
  const scaledH = EMBLEM.height * scale;
  const offsetX = Number(((size - scaledW) / 2).toFixed(2));
  const offsetY = Number(((size - scaledH) / 2).toFixed(2));
  return `<!doctype html>
<html>
<head>
<meta charset="utf-8" />
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  html, body { width: ${size}px; height: ${size}px; background: ${c.bg}; overflow: hidden; }
</style>
</head>
<body>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${size} ${size}" width="${size}" height="${size}">
  <rect width="${size}" height="${size}" fill="${c.bg}" />
  <g transform="translate(${offsetX} ${offsetY}) scale(${scale})">
    <path fill="${c.primary}" d="${EMBLEM.path}" />
  </g>
</svg>
</body>
</html>`;
}

function buildOgImageHtml() {
  const c = PALETTE.dark;
  const fontSize = 27;
  const lineHeight = 26.325; // 0.975 * 27
  const startY = 228;
  const wordmarkX = 376;

  const textLines = WORDMARK_ROWS.map((row, idx) => {
    const y = (startY + idx * lineHeight).toFixed(3).replace(/\.?0+$/, "");
    return `  <text x="${wordmarkX}" y="${y}" class="wm" fill="${c.primary}" xml:space="preserve">${row}</text>`;
  }).join("\n");

  // Emblem scaled 1.38x (220.8 x 154.56) aligned with the 6-row wordmark block (y ~ 205..360)
  return `<!doctype html>
<html>
<head>
<meta charset="utf-8" />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600&family=Roboto+Mono:wght@400;500;700&display=swap" rel="stylesheet" />
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  html, body { width: 1200px; height: 630px; background: ${c.bg}; overflow: hidden; }
  .wm { font-family: 'Roboto Mono', ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: ${fontSize}px; font-weight: 500; white-space: pre; }
  .summary { font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif; font-size: 27px; font-weight: 400; letter-spacing: -0.015em; }
  .meta { font-family: 'Roboto Mono', ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 18px; font-weight: 400; }
</style>
</head>
<body>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 630" width="1200" height="630">
  <rect width="1200" height="630" fill="${c.bg}" />
  <g transform="translate(108 205) scale(1.38)">
    <path fill="${c.primary}" d="${EMBLEM.path}" />
  </g>
${textLines}
  <text x="108" y="428" class="summary" fill="${c.secondary}">${OG_SUMMARY}</text>
  <line x1="108" y1="518" x2="1092" y2="518" stroke="${c.hairline}" stroke-width="1" />
  <text x="108" y="558" class="meta" fill="${c.primary}">${SITE_HOST}</text>
  <text x="1092" y="558" class="meta" fill="${c.secondary}" text-anchor="end">Apache-2.0</text>
</svg>
</body>
</html>`;
}

// ---------------------------------------------------------------------------
// 3. Playwright Loader & PNG Renderer
// ---------------------------------------------------------------------------

async function loadPlaywright() {
  const candidates = [
    "playwright",
    "playwright-core",
    "/tmp/pw-runner/node_modules/playwright/index.js",
    "/tmp/pw-runner/node_modules/playwright-core/index.js",
  ];
  const req = createRequire(import.meta.url);
  for (const mod of candidates) {
    try {
      return req(mod);
    } catch {
      // try next candidate
    }
  }
  throw new Error(
    "Playwright not found. Install playwright or set NODE_PATH to a Playwright installation."
  );
}

async function renderPng(browser, html, width, height, outPath) {
  const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
  await page.setContent(html, { waitUntil: "networkidle" });
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: outPath, type: "png" });
  await page.close();
}

// ---------------------------------------------------------------------------
// 4. Main
// ---------------------------------------------------------------------------

async function main() {
  const outputs = {
    logoLight: path.join(repoRoot, "docs", "assets", "logo_light.svg"),
    logoDark: path.join(repoRoot, "docs", "assets", "logo_dark.svg"),
    emblemAdaptive: path.join(repoRoot, "docs", "logo.svg"),
    emblemLight: path.join(repoRoot, "docs", "logo_light.svg"),
    emblemDark: path.join(repoRoot, "docs", "logo_dark.svg"),
    upMark: path.join(repoRoot, "website", "src", "components", "UpMark.upx"),
    faviconSvg: path.join(repoRoot, "website", "public", "favicon.svg"),
    favicon32: path.join(repoRoot, "website", "public", "favicon-32x32.png"),
    appleTouchIcon: path.join(repoRoot, "website", "public", "apple-touch-icon.png"),
    ogImage: path.join(repoRoot, "website", "public", "og-image.png"),
  };

  for (const filePath of Object.values(outputs)) {
    fs.mkdirSync(path.dirname(filePath), { recursive: true });
  }

  fs.writeFileSync(outputs.logoLight, buildReadmeLogoSvg("light"), "utf8");
  fs.writeFileSync(outputs.logoDark, buildReadmeLogoSvg("dark"), "utf8");
  fs.writeFileSync(outputs.emblemAdaptive, buildStandaloneEmblemSvg("adaptive"), "utf8");
  fs.writeFileSync(outputs.emblemLight, buildStandaloneEmblemSvg("light"), "utf8");
  fs.writeFileSync(outputs.emblemDark, buildStandaloneEmblemSvg("dark"), "utf8");
  fs.writeFileSync(outputs.upMark, buildUpMarkUpx(), "utf8");
  fs.writeFileSync(outputs.faviconSvg, buildFaviconSvg(), "utf8");

  console.log("[brand] wrote SVG and UPX assets:");
  console.log("  -", path.relative(repoRoot, outputs.logoLight));
  console.log("  -", path.relative(repoRoot, outputs.logoDark));
  console.log("  -", path.relative(repoRoot, outputs.emblemAdaptive));
  console.log("  -", path.relative(repoRoot, outputs.emblemLight));
  console.log("  -", path.relative(repoRoot, outputs.emblemDark));
  console.log("  -", path.relative(repoRoot, outputs.upMark));
  console.log("  -", path.relative(repoRoot, outputs.faviconSvg));

  const pw = await loadPlaywright();
  const browser = await pw.chromium.launch({ headless: true });
  try {
    await renderPng(browser, buildSquareIconHtml(32), 32, 32, outputs.favicon32);
    await renderPng(browser, buildSquareIconHtml(180), 180, 180, outputs.appleTouchIcon);
    await renderPng(browser, buildOgImageHtml(), 1200, 630, outputs.ogImage);
  } finally {
    await browser.close();
  }

  console.log("[brand] rendered PNG assets:");
  console.log("  -", path.relative(repoRoot, outputs.favicon32));
  console.log("  -", path.relative(repoRoot, outputs.appleTouchIcon));
  console.log("  -", path.relative(repoRoot, outputs.ogImage));
}

main().catch((err) => {
  console.error("[brand] fatal:", err);
  process.exit(1);
});
