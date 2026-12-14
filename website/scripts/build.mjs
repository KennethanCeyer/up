import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

const rootDir = path.resolve(path.dirname(new URL(import.meta.url).pathname), "..");
const distDir = path.join(rootDir, "dist");
const ssrDir = path.join(rootDir, ".ssr");
const cacheDir = path.join(rootDir, ".cache");
const SITE_URL = "https://uplang.dev";
const UPX_RELEASE_URL =
  process.env.UPTRANS_DOWNLOAD_URL ||
  process.env.UPX_DOWNLOAD_URL ||
  "https://github.com/KennethanCeyer/uptrans/releases/download/v0.1.0/uptrans-linux-x86_64";

function isExecutable(filePath) {
  try {
    fs.accessSync(filePath, fs.constants.X_OK);
    return true;
  } catch {
    return false;
  }
}

async function resolveUpxBinary() {
  const candidates = [
    process.env.UPX_BIN,
    process.env.UPTRANS_BIN,
    path.join(os.homedir(), ".local/bin/uptrans"),
    path.join(cacheDir, "upx"),
    "/usr/local/bin/upx",
    "/usr/bin/upx",
  ].filter(Boolean);

  for (const c of candidates) {
    if (isExecutable(c)) return c;
  }

  try {
    const found = execFileSync("which", ["upx"], { encoding: "utf8" }).trim();
    if (found && isExecutable(found)) return found;
  } catch {}

  if (process.platform !== "linux" || process.arch !== "x64") {
    throw new Error(
      `upx binary not found on PATH. Install upx or set UPX_BIN before building on ${process.platform}/${process.arch}.`
    );
  }

  fs.mkdirSync(cacheDir, { recursive: true });
  const target = path.join(cacheDir, "upx");
  console.log(`[build] downloading upx binary from ${UPX_RELEASE_URL}`);
  const resp = await fetch(UPX_RELEASE_URL, { redirect: "follow" });
  if (!resp.ok) {
    throw new Error(`Failed to download upx (${resp.status} ${resp.statusText})`);
  }
  const buf = Buffer.from(await resp.arrayBuffer());
  fs.writeFileSync(target, buf, { mode: 0o755 });
  fs.chmodSync(target, 0o755);
  return target;
}

function escapeAttr(str) {
  return String(str)
    .replaceAll("&", "&amp;")
    .replaceAll('"', "&quot;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;");
}

function injectSeo(templateHtml, route, ssrHtml, meta) {
  const canonical = `${SITE_URL}${route === "/" ? "/" : route}`;
  const jsonLd = JSON.stringify({
    "@context": "https://schema.org",
    "@type": route.startsWith("/docs") ? "TechArticle" : "SoftwareApplication",
    name: meta.title,
    description: meta.description,
    url: canonical,
    applicationCategory: "DeveloperApplication",
    operatingSystem: "Linux, macOS, Windows",
    license: "https://www.apache.org/licenses/LICENSE-2.0",
    codeRepository: "https://github.com/KennethanCeyer/up",
  });

  let html = templateHtml;
  html = html.replace(/<title>[^<]*<\/title>/, `<title>${escapeAttr(meta.title)}</title>`);
  html = html.replace(
    /<meta name="description" content="[^"]*"\s*\/>/,
    `<meta name="description" content="${escapeAttr(meta.description)}" />`
  );
  html = html.replace(
    /<link rel="canonical" href="[^"]*"\s*\/>/,
    `<link rel="canonical" href="${escapeAttr(canonical)}" />`
  );
  html = html.replace(
    /<meta property="og:title" content="[^"]*"\s*\/>/,
    `<meta property="og:title" content="${escapeAttr(meta.title)}" />`
  );
  html = html.replace(
    /<meta property="og:description" content="[^"]*"\s*\/>/,
    `<meta property="og:description" content="${escapeAttr(meta.description)}" />`
  );
  html = html.replace(
    /<meta property="og:url" content="[^"]*"\s*\/>/,
    `<meta property="og:url" content="${escapeAttr(canonical)}" />`
  );
  html = html.replace(
    /<meta name="twitter:title" content="[^"]*"\s*\/>/,
    `<meta name="twitter:title" content="${escapeAttr(meta.title)}" />`
  );
  html = html.replace(
    /<meta name="twitter:description" content="[^"]*"\s*\/>/,
    `<meta name="twitter:description" content="${escapeAttr(meta.description)}" />`
  );
  html = html.replace(
    "<!--SEO_EXTRA-->",
    `<script type="application/ld+json">${jsonLd}</script>`
  );
  html = html.replace("<!--SSR_OUTLET-->", ssrHtml);
  return html;
}

async function main() {
  const upxBin = await resolveUpxBinary();
  fs.rmSync(distDir, { recursive: true, force: true });
  fs.rmSync(ssrDir, { recursive: true, force: true });

  console.log(`[build] bundling client app with ${upxBin}`);
  execFileSync(
    upxBin,
    [
      "web",
      "bundle",
      "src/main.upx",
      "-o",
      "dist",
      "--minify",
      "--sourcemap",
      "--html",
      "index.html",
      "--public-dir",
      "public",
      "--no-check",
    ],
    { cwd: rootDir, stdio: "inherit" }
  );

  console.log("[build] emitting SSR modules via upx emit-js");
  execFileSync(upxBin, ["emit-js", "src", "-o", ".ssr", "--no-check"], {
    cwd: rootDir,
    stdio: "inherit",
  });

  const ssrMod = await import(pathToFileURL(path.join(ssrDir, "ssr.js")).href);
  const routes = ssrMod.getPrerenderRoutes();
  const baseHtml = fs.readFileSync(path.join(distDir, "index.html"), "utf8");

  for (const r of routes) {
    const rendered = ssrMod.renderRoute(r.path);
    const fullHtml = injectSeo(baseHtml, r.path, rendered, r);
    const outFile =
      r.path === "/"
        ? path.join(distDir, "index.html")
        : path.join(distDir, r.path.replace(/^\/+/, ""), "index.html");
    fs.mkdirSync(path.dirname(outFile), { recursive: true });
    fs.writeFileSync(outFile, fullHtml, "utf8");
  }

  const today = new Date().toISOString().slice(0, 10);
  const sitemapUrls = routes
    .map((r) => {
      const loc = `${SITE_URL}${r.path === "/" ? "/" : r.path}`;
      const prio = r.path === "/" ? "1.0" : r.path.startsWith("/docs") ? "0.8" : "0.9";
      return `  <url>\n    <loc>${loc}</loc>\n    <lastmod>${today}</lastmod>\n    <priority>${prio}</priority>\n  </url>`;
    })
    .join("\n");
  const sitemap = `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${sitemapUrls}\n</urlset>\n`;
  fs.writeFileSync(path.join(distDir, "sitemap.xml"), sitemap, "utf8");

  console.log(`[build] pre-rendered ${routes.length} SSR/SEO route(s) + sitemap.xml into dist/`);
}

main().catch((err) => {
  console.error("[build] fatal:", err);
  process.exit(1);
});
