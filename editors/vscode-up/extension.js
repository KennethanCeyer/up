const vscode = require("vscode");
const fs = require("fs");
const path = require("path");
const os = require("os");
const { spawn } = require("child_process");

function resolveServerBinary(name) {
  if (name.includes("/") || name.includes("\\")) return name;
  const candidates = [
    path.join(os.homedir(), ".local", "bin", name),
    path.join("/usr/local/bin", name),
    path.join("/usr/bin", name),
  ];
  for (const c of candidates) {
    try {
      if (fs.existsSync(c)) return c;
    } catch (_) {}
  }
  return name;
}

class LspClient {
  constructor(name, serverPath, diagCollection, onRestarted) {
    this.name = name;
    this.serverPath = resolveServerBinary(serverPath);
    this.diagCollection = diagCollection;
    this.onRestarted = onRestarted;
    this.proc = null;
    this.nextId = 1;
    this.pending = new Map();
    this.syncedUris = new Set();
    this.buffer = Buffer.alloc(0);
    this.ready = false;
    this.stopped = false;
    this.lastMtimeMs = this.getServerMtime();
    this.watcher = null;
  }

  getServerMtime() {
    try {
      return fs.statSync(this.serverPath).mtimeMs;
    } catch (_) {
      return 0;
    }
  }

  start() {
    this.stopped = false;
    this.buffer = Buffer.alloc(0);
    this.syncedUris.clear();
    this.lastMtimeMs = this.getServerMtime();
    this.proc = spawn(this.serverPath, ["lsp"], { stdio: ["pipe", "pipe", "pipe"] });
    this.proc.stdout.on("data", (chunk) => this.onData(chunk));
    this.proc.on("error", () => {
      this.ready = false;
      for (const [, p] of this.pending) {
        clearTimeout(p.timer);
        p.resolve(null);
      }
      this.pending.clear();
    });
    this.proc.on("exit", () => {
      this.ready = false;
      for (const [, p] of this.pending) {
        clearTimeout(p.timer);
        p.resolve(null);
      }
      this.pending.clear();
      if (!this.stopped) {
        setTimeout(() => this.restart(), 400);
      }
    });

    if (!this.watcher) {
      this.watcher = setInterval(() => {
        if (this.stopped) return;
        const m = this.getServerMtime();
        if (m && m !== this.lastMtimeMs) {
          this.restart();
        }
      }, 2000);
    }

    return this.request("initialize", {
      processId: process.pid,
      rootUri: null,
      capabilities: {},
    }, 5000).then((res) => {
      if (res) {
        this.notify("initialized", {});
        this.ready = true;
      }
    });
  }

  async restart() {
    if (this.stopped) return;
    if (this.proc) {
      const old = this.proc;
      this.proc = null;
      try {
        old.removeAllListeners("exit");
        old.kill();
      } catch (_) {}
    }
    this.diagCollection.clear();
    try {
      await this.start();
      if (this.onRestarted) this.onRestarted();
    } catch (_) {}
  }

  stop() {
    this.stopped = true;
    if (this.watcher) {
      clearInterval(this.watcher);
      this.watcher = null;
    }
    if (this.proc) {
      try {
        this.notify("exit", {});
        this.proc.kill();
      } catch (_) {}
      this.proc = null;
    }
  }

  sendRaw(obj) {
    if (!this.proc || !this.proc.stdin.writable) return;
    const body = Buffer.from(JSON.stringify(obj), "utf8");
    const header = Buffer.from(`Content-Length: ${body.length}\r\n\r\n`, "utf8");
    this.proc.stdin.write(Buffer.concat([header, body]));
  }

  notify(method, params) {
    this.sendRaw({ jsonrpc: "2.0", method, params });
  }

  ensureSynced(doc) {
    if (!this.ready) return;
    const u = doc.uri.toString();
    if (!this.syncedUris.has(u)) {
      this.syncedUris.add(u);
      this.notify("textDocument/didOpen", {
        textDocument: {
          uri: u,
          languageId: doc.languageId,
          version: doc.version,
          text: doc.getText(),
        },
      });
    }
  }

  request(method, params, timeoutMs = 3000) {
    const id = this.nextId++;
    return new Promise((resolve) => {
      const timer = setTimeout(() => {
        if (this.pending.has(id)) {
          this.pending.delete(id);
          resolve(null);
        }
      }, timeoutMs);
      this.pending.set(id, { resolve, timer });
      this.sendRaw({ jsonrpc: "2.0", id, method, params });
    });
  }

  onData(chunk) {
    this.buffer = Buffer.concat([this.buffer, chunk]);
    while (true) {
      const sepIdx = this.buffer.indexOf("\r\n\r\n");
      if (sepIdx === -1) return;
      const headerStr = this.buffer.slice(0, sepIdx).toString("ascii");
      const m = /Content-Length:\s*(\d+)/i.exec(headerStr);
      if (!m) {
        this.buffer = this.buffer.slice(sepIdx + 4);
        continue;
      }
      const len = parseInt(m[1], 10);
      const total = sepIdx + 4 + len;
      if (this.buffer.length < total) return;
      const body = this.buffer.slice(sepIdx + 4, total).toString("utf8");
      this.buffer = this.buffer.slice(total);
      try {
        this.handleMessage(JSON.parse(body));
      } catch (_) {}
    }
  }

  handleMessage(msg) {
    if (msg.id !== undefined && this.pending.has(msg.id)) {
      const p = this.pending.get(msg.id);
      this.pending.delete(msg.id);
      clearTimeout(p.timer);
      p.resolve(msg.result);
      return;
    }
    if (msg.method === "textDocument/publishDiagnostics" && msg.params) {
      const uri = vscode.Uri.parse(msg.params.uri);
      const diags = (msg.params.diagnostics || []).map((d) => {
        const range = new vscode.Range(
          d.range.start.line,
          d.range.start.character,
          d.range.end.line,
          d.range.end.character
        );
        const diag = new vscode.Diagnostic(range, d.message, vscode.DiagnosticSeverity.Error);
        diag.source = this.name;
        return diag;
      });
      this.diagCollection.set(uri, diags);
    }
  }
}

let upClient = null;
let upxClient = null;

function pickPrimaryClient(doc) {
  if (doc.languageId === "upx") return upxClient;
  if (doc.languageId === "up") {
    const txt = doc.getText();
    // If `.up` uses JS/TS web-bundler exports/imports, prefer upxClient directly!
    if (/^\s*export\s+/m.test(txt) || /^\s*import\s+[\{*]/m.test(txt)) {
      return upxClient && upxClient.ready ? upxClient : upClient;
    }
    return upClient;
  }
  return null;
}

async function activate(context) {
  const upCfg = vscode.workspace.getConfiguration("up");
  const upxCfg = vscode.workspace.getConfiguration("upx");
  const upServerPath = upCfg.get("serverPath") || "up";
  const upxServerPath = upxCfg.get("serverPath") || "upx";

  const upDiags = vscode.languages.createDiagnosticCollection("up");
  const upxDiags = vscode.languages.createDiagnosticCollection("upx");
  context.subscriptions.push(upDiags, upxDiags);

  const syncOpen = (doc) => {
    const c = pickPrimaryClient(doc);
    if (!c || !c.ready) return;
    c.ensureSynced(doc);
  };

  const syncAllOpen = () => {
    for (const doc of vscode.workspace.textDocuments) {
      syncOpen(doc);
    }
  };

  upClient = new LspClient("up", upServerPath, upDiags, syncAllOpen);
  upxClient = new LspClient("upx", upxServerPath, upxDiags, syncAllOpen);

  await Promise.allSettled([upClient.start(), upxClient.start()]);
  syncAllOpen();

  const selectors = ["up", "upx"];

  context.subscriptions.push(
    vscode.workspace.onDidOpenTextDocument(syncOpen),
    vscode.workspace.onDidChangeTextDocument((e) => {
      const c = pickPrimaryClient(e.document);
      if (!c || !c.ready) return;
      const u = e.document.uri.toString();
      c.syncedUris.add(u);
      c.notify("textDocument/didChange", {
        textDocument: { uri: u, version: e.document.version },
        contentChanges: [{ text: e.document.getText() }],
      });
    }),
    vscode.workspace.onDidCloseTextDocument((doc) => {
      const u = doc.uri.toString();
      for (const c of [upClient, upxClient]) {
        if (c && c.ready && c.syncedUris.has(u)) {
          c.syncedUris.delete(u);
          c.notify("textDocument/didClose", { textDocument: { uri: u } });
        }
      }
    }),
    vscode.languages.registerHoverProvider(selectors, {
      async provideHover(doc, pos) {
        const primary = pickPrimaryClient(doc);
        const order = primary === upClient ? [upClient, upxClient] : [upxClient, upClient];
        for (const c of order) {
          if (!c || !c.ready) continue;
          c.ensureSynced(doc);
          const res = await c.request("textDocument/hover", {
            textDocument: { uri: doc.uri.toString() },
            position: { line: pos.line, character: pos.character },
          });
          if (res && res.contents) {
            const val = typeof res.contents === "string" ? res.contents : res.contents.value;
            const md = new vscode.MarkdownString(val);
            md.isTrusted = true;
            return new vscode.Hover(md);
          }
          if (doc.languageId === "upx") break;
        }
        return null;
      },
    }),
    vscode.languages.registerInlayHintsProvider("up", {
      async provideInlayHints(doc) {
        if (pickPrimaryClient(doc) !== upClient || !upClient || !upClient.ready) return [];
        upClient.ensureSynced(doc);
        const res = await upClient.request("textDocument/inlayHint", {
          textDocument: { uri: doc.uri.toString() },
        });
        if (!Array.isArray(res)) return [];
        return res.map((h) => {
          const hint = new vscode.InlayHint(
            new vscode.Position(h.position.line, h.position.character),
            h.label,
            vscode.InlayHintKind.Type
          );
          hint.paddingLeft = !!h.paddingLeft;
          hint.paddingRight = !!h.paddingRight;
          return hint;
        });
      },
    }),
    vscode.languages.registerCompletionItemProvider(
      selectors,
      {
        async provideCompletionItems(doc, pos) {
          const c = pickPrimaryClient(doc);
          if (!c || !c.ready) return [];
          c.ensureSynced(doc);
          const res = await c.request("textDocument/completion", {
            textDocument: { uri: doc.uri.toString() },
            position: { line: pos.line, character: pos.character },
          });
          const items = Array.isArray(res) ? res : (res && Array.isArray(res.items) ? res.items : []);
          return items.map((item) => {
            const ci = new vscode.CompletionItem(item.label, item.kind);
            if (item.detail) ci.detail = item.detail;
            return ci;
          });
        },
      },
      "."
    ),
    vscode.languages.registerDefinitionProvider(selectors, {
      async provideDefinition(doc, pos) {
        const primary = pickPrimaryClient(doc);
        const order = primary === upClient ? [upClient, upxClient] : [upxClient, upClient];
        for (const c of order) {
          if (!c || !c.ready) continue;
          c.ensureSynced(doc);
          const res = await c.request("textDocument/definition", {
            textDocument: { uri: doc.uri.toString() },
            position: { line: pos.line, character: pos.character },
          });
          if (res && res.uri && res.range) {
            return new vscode.Location(
              vscode.Uri.parse(res.uri),
              new vscode.Range(
                res.range.start.line,
                res.range.start.character,
                res.range.end.line,
                res.range.end.character
              )
            );
          }
          if (doc.languageId === "upx") break;
        }
        return null;
      },
    })
  );
}

function deactivate() {
  if (upClient) {
    upClient.stop();
    upClient = null;
  }
  if (upxClient) {
    upxClient.stop();
    upxClient = null;
  }
}

module.exports = { activate, deactivate };
