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
const UPTRANS_DOWNLOAD_URLS = [
  process.env.UPTRANS_DOWNLOAD_URL,
  process.env.UPX_DOWNLOAD_URL,
  "https://github.com/KennethanCeyer/uptrans/releases/latest/download/uptrans-linux-x86_64",
  "https://github.com/KennethanCeyer/uptrans/releases/download/v0.2.2/uptrans-linux-x86_64",
].filter((u, idx, arr) => Boolean(u) && arr.indexOf(u) === idx);

function isExecutable(filePath) {
  try {
    fs.accessSync(filePath, fs.constants.X_OK);
    return true;
  } catch {
    return false;
  }
}

function supportsWebBundle(filePath) {
  if (!isExecutable(filePath)) return false;
  try {
    const out = execFileSync(filePath, ["--help"], {
      encoding: "utf8",
      stdio: ["ignore", "pipe", "pipe"],
      timeout: 5000,
    });
    return out.includes("web bundle") && out.includes("emit-js");
  } catch {
    return false;
  }
}

async function downloadWithRetry(url, attempts = 3) {
  let lastErr = null;
  for (let i = 1; i <= attempts; i++) {
    try {
      const resp = await fetch(url, { redirect: "follow" });
      if (resp.ok) {
        return Buffer.from(await resp.arrayBuffer());
      }
      lastErr = new Error(`HTTP ${resp.status} ${resp.statusText}`.trim());
      if (resp.status === 404) break;
    } catch (err) {
      lastErr = err;
    }
    if (i < attempts) {
      await new Promise((r) => setTimeout(r, 400 * i));
    }
  }
  throw lastErr || new Error("download failed");
}

async function resolveBundlerBinary() {
  const candidates = [
    process.env.UPTRANS_BIN,
    process.env.UPX_BIN,
    path.join(os.homedir(), ".local/bin/uptrans"),
    path.join(cacheDir, "uptrans"),
    "/usr/local/bin/uptrans",
    "/usr/bin/uptrans",
  ].filter(Boolean);

  for (const c of candidates) {
    if (supportsWebBundle(c)) return c;
  }

  try {
    const found = execFileSync("which", ["uptrans"], {
      encoding: "utf8",
      stdio: ["ignore", "pipe", "ignore"],
    }).trim();
    if (found && supportsWebBundle(found)) return found;
  } catch {}

  if (process.platform !== "linux" || process.arch !== "x64") {
    throw new Error(
      `uptrans binary not found on PATH. Install uptrans or set UPTRANS_BIN before building on ${process.platform}/${process.arch}.`
    );
  }

  fs.mkdirSync(cacheDir, { recursive: true });
  const target = path.join(cacheDir, "uptrans");
  const errors = [];
  for (const url of UPTRANS_DOWNLOAD_URLS) {
    console.log(`[build] downloading uptrans binary from ${url}`);
    try {
      const buf = await downloadWithRetry(url, 3);
      const tmp = `${target}.tmp.${process.pid}`;
      fs.writeFileSync(tmp, buf, { mode: 0o755 });
      fs.chmodSync(tmp, 0o755);
      if (!supportsWebBundle(tmp)) {
        fs.rmSync(tmp, { force: true });
        throw new Error("downloaded binary does not support web bundle / emit-js");
      }
      fs.renameSync(tmp, target);
      return target;
    } catch (err) {
      errors.push(`${url}: ${err.message}`);
    }
  }
  throw new Error(`Failed to download uptrans binary:\n  ${errors.join("\n  ")}`);
}

function escapeAttr(str) {
  return String(str)
    .replaceAll("&", "&amp;")
    .replaceAll('"', "&quot;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;");
}

const SECTION_LABELS = {
  docs: "Docs",
  reference: "Reference",
  install: "Install",
  downloads: "Downloads",
  benchmarks: "Benchmarks",
  playground: "Playground",
  blog: "Blog",
};

function cleanBreadcrumbTitle(title) {
  return String(title || "")
    .replace(/\s*[—|\-]\s*(up|upx|uptrans|uplift|upkit|upterm|upcom|upped|termrec|coffee-bun).*$/i, "")
    .trim();
}

function buildBreadcrumbs(route, title, routeSet) {
  if (!route || route === "/") return null;
  const segs = route.replace(/^\/+/, "").split("/").filter(Boolean);
  if (segs.length === 0) return null;

  const items = [{ "@type": "ListItem", position: 1, name: "Home", item: `${SITE_URL}/` }];
  const section = segs[0];
  const sectionPath = `/${section}`;
  const sectionName = SECTION_LABELS[section] || section.charAt(0).toUpperCase() + section.slice(1);

  if (segs.length === 1) {
    items.push({
      "@type": "ListItem",
      position: 2,
      name: sectionName,
      item: `${SITE_URL}${route}`,
    });
  } else {
    if (routeSet && routeSet.has(sectionPath)) {
      items.push({
        "@type": "ListItem",
        position: 2,
        name: sectionName,
        item: `${SITE_URL}${sectionPath}`,
      });
      items.push({
        "@type": "ListItem",
        position: 3,
        name: cleanBreadcrumbTitle(title) || segs[segs.length - 1],
        item: `${SITE_URL}${route}`,
      });
    } else {
      items.push({
        "@type": "ListItem",
        position: 2,
        name: cleanBreadcrumbTitle(title) || segs[segs.length - 1],
        item: `${SITE_URL}${route}`,
      });
    }
  }

  return {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: items,
  };
}

function injectSeo(templateHtml, route, ssrHtml, meta, routeSet) {
  const canonical = `${SITE_URL}${route === "/" ? "/" : route}`;
  const authorObj = {
    "@type": "Person",
    name: "Sungmin Han",
    url: "https://www.sungmin.me",
  };
  const jsonLdList = [];
  const breadcrumb = buildBreadcrumbs(route, meta.title, routeSet);
  if (breadcrumb) jsonLdList.push(breadcrumb);

  if (route === "/") {
    const navOrder = ["docs", "reference", "install", "downloads", "benchmarks", "playground", "blog"];
    const navItems = navOrder
      .filter((sec) => routeSet && routeSet.has(`/${sec}`))
      .map((sec) => ({
        "@context": "https://schema.org",
        "@type": "SiteNavigationElement",
        name: SECTION_LABELS[sec],
        url: `${SITE_URL}/${sec}`,
      }));
    jsonLdList.push(
      {
        "@context": "https://schema.org",
        "@type": "WebSite",
        name: meta.title,
        description: meta.description,
        url: SITE_URL,
        inLanguage: "en",
        author: authorObj,
      },
      {
        "@context": "https://schema.org",
        "@type": "SoftwareApplication",
        name: meta.title,
        description: meta.description,
        url: canonical,
        applicationCategory: "DeveloperApplication",
        operatingSystem: "Linux, macOS, Windows",
        license: "https://www.apache.org/licenses/LICENSE-2.0",
        codeRepository: "https://github.com/KennethanCeyer/up",
        author: authorObj,
      },
      ...navItems
    );
  } else if (route.startsWith("/blog/")) {
    const blogOgImage = meta.ogImage ? `${SITE_URL}${meta.ogImage}` : `${SITE_URL}/og-image.png`;
    jsonLdList.push({
      "@context": "https://schema.org",
      "@type": "BlogPosting",
      headline: cleanBreadcrumbTitle(meta.title),
      description: meta.description,
      image: blogOgImage,
      datePublished: meta.date || undefined,
      dateModified: meta.date || undefined,
      url: canonical,
      mainEntityOfPage: { "@type": "WebPage", "@id": canonical },
      inLanguage: "en",
      keywords: (meta.tags || []).join(", ") || undefined,
      author: authorObj,
      publisher: {
        "@type": "Organization",
        name: "up",
        url: SITE_URL,
        logo: { "@type": "ImageObject", url: `${SITE_URL}/apple-touch-icon.png` },
      },
      isPartOf: { "@type": "Blog", name: "up Blog", url: `${SITE_URL}/blog` },
    });
  } else if (route === "/blog") {
    jsonLdList.push({
      "@context": "https://schema.org",
      "@type": "Blog",
      name: meta.title,
      description: meta.description,
      url: canonical,
      inLanguage: "en",
      author: authorObj,
      isPartOf: { "@type": "WebSite", url: SITE_URL },
    });
  } else if (route.startsWith("/docs") || route.startsWith("/reference")) {
    jsonLdList.push({
      "@context": "https://schema.org",
      "@type": "TechArticle",
      headline: meta.title,
      description: meta.description,
      url: canonical,
      mainEntityOfPage: { "@type": "WebPage", "@id": canonical },
      inLanguage: "en",
      author: authorObj,
      isPartOf: { "@type": "WebSite", url: SITE_URL },
    });
  } else {
    jsonLdList.push({
      "@context": "https://schema.org",
      "@type": "WebPage",
      name: meta.title,
      description: meta.description,
      url: canonical,
      inLanguage: "en",
      isPartOf: { "@type": "WebSite", url: SITE_URL },
    });
  }

  const jsonLd = JSON.stringify(jsonLdList.length === 1 ? jsonLdList[0] : jsonLdList);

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
  const ogType = meta.ogType || (route.startsWith("/blog/") ? "article" : "website");
  const ogImageUrl = meta.ogImage ? `${SITE_URL}${meta.ogImage}` : `${SITE_URL}/og-image.png`;
  const ogImageType = /\.(jpe?g)$/i.test(ogImageUrl) ? "image/jpeg" : "image/png";
  const ogImageAlt = meta.ogImageAlt || "up programming language logo and overview card";

  html = html.replace(
    /<meta property="og:type" content="[^"]*"\s*\/>/,
    `<meta property="og:type" content="${escapeAttr(ogType)}" />`
  );
  html = html.replace(
    /<meta property="og:url" content="[^"]*"\s*\/>/,
    `<meta property="og:url" content="${escapeAttr(canonical)}" />`
  );
  html = html.replace(
    /<meta property="og:image" content="[^"]*"\s*\/>/,
    `<meta property="og:image" content="${escapeAttr(ogImageUrl)}" />`
  );
  html = html.replace(
    /<meta property="og:image:secure_url" content="[^"]*"\s*\/>/,
    `<meta property="og:image:secure_url" content="${escapeAttr(ogImageUrl)}" />`
  );
  html = html.replace(
    /<meta property="og:image:type" content="[^"]*"\s*\/>/,
    `<meta property="og:image:type" content="${escapeAttr(ogImageType)}" />`
  );
  html = html.replace(
    /<meta property="og:image:width" content="[^"]*"\s*\/>/,
    `<meta property="og:image:width" content="1200" />`
  );
  html = html.replace(
    /<meta property="og:image:height" content="[^"]*"\s*\/>/,
    `<meta property="og:image:height" content="630" />`
  );
  html = html.replace(
    /<meta property="og:image:alt" content="[^"]*"\s*\/>/,
    `<meta property="og:image:alt" content="${escapeAttr(ogImageAlt)}" />`
  );
  html = html.replace(
    /<meta name="twitter:card" content="[^"]*"\s*\/>/,
    `<meta name="twitter:card" content="summary_large_image" />`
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
    /<meta name="twitter:image" content="[^"]*"\s*\/>/,
    `<meta name="twitter:image" content="${escapeAttr(ogImageUrl)}" />`
  );
  html = html.replace(
    /<meta name="twitter:image:alt" content="[^"]*"\s*\/>/,
    `<meta name="twitter:image:alt" content="${escapeAttr(ogImageAlt)}" />`
  );

  const extraMetaLines = [];
  if (route.startsWith("/blog/")) {
    if (meta.date) {
      extraMetaLines.push(`<meta property="article:published_time" content="${escapeAttr(meta.date)}T00:00:00Z" />`);
      extraMetaLines.push(`<meta property="article:modified_time" content="${escapeAttr(meta.date)}T00:00:00Z" />`);
    }
    extraMetaLines.push(`<meta property="article:author" content="https://www.sungmin.me" />`);
    for (const tag of meta.tags || []) {
      extraMetaLines.push(`<meta property="article:tag" content="${escapeAttr(tag)}" />`);
    }
  }
  extraMetaLines.push(`<script type="application/ld+json">${jsonLd}</script>`);
  html = html.replace("<!--SEO_EXTRA-->", extraMetaLines.join("\n  "));
  html = html.replace("<!--SSR_OUTLET-->", ssrHtml);
  return html;
}

async function main() {
  const bundlerBin = await resolveBundlerBinary();
  fs.rmSync(distDir, { recursive: true, force: true });
  fs.rmSync(ssrDir, { recursive: true, force: true });

  console.log(`[build] bundling client app with ${bundlerBin}`);
  execFileSync(
    bundlerBin,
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

  console.log(`[build] emitting SSR modules via ${path.basename(bundlerBin)} emit-js`);
  execFileSync(bundlerBin, ["emit-js", "src", "-o", ".ssr", "--no-check"], {
    cwd: rootDir,
    stdio: "inherit",
  });

  const ssrMod = await import(pathToFileURL(path.join(ssrDir, "ssr.js")).href);
  const routes = ssrMod.getPrerenderRoutes();
  const routeSet = new Set(routes.map((r) => r.path));
  const baseHtml = fs.readFileSync(path.join(distDir, "index.html"), "utf8");

  for (const r of routes) {
    const rendered = ssrMod.renderRoute(r.path);
    const fullHtml = injectSeo(baseHtml, r.path, rendered, r, routeSet);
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

  execFileSync(process.execPath, [path.join(rootDir, "scripts", "verify-entities.mjs")], {
    cwd: rootDir,
    stdio: "inherit",
  });
}

main().catch((err) => {
  console.error("[build] fatal:", err);
  process.exit(1);
});
