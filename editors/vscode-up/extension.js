const vscode = require("vscode");
const fs = require("fs");
const path = require("path");
const os = require("os");
const { spawn } = require("child_process");

function expandHome(inputPath) {
  if (!inputPath || typeof inputPath !== "string") return "";
  const trimmed = inputPath.trim();
  if (trimmed === "~") return os.homedir();
  if (trimmed.startsWith("~/") || trimmed.startsWith("~\\")) {
    return path.join(os.homedir(), trimmed.slice(2));
  }
  return trimmed;
}

function resolveServerBinary(rawName) {
  const expanded = expandHome(rawName);
  if (!expanded) return rawName;

  const isWin = process.platform === "win32";
  if (expanded.includes("/") || expanded.includes("\\")) {
    if (fs.existsSync(expanded)) return expanded;
    if (isWin && !expanded.toLowerCase().endsWith(".exe") && fs.existsSync(`${expanded}.exe`)) {
      return `${expanded}.exe`;
    }
    return expanded;
  }

  const dirs = [];
  if (isWin) {
    if (process.env.LOCALAPPDATA) dirs.push(path.join(process.env.LOCALAPPDATA, "up", "bin"));
    if (process.env.ProgramFiles) dirs.push(path.join(process.env.ProgramFiles, "up", "bin"));
    dirs.push(path.join(os.homedir(), ".local", "bin"));
    dirs.push(path.join(os.homedir(), ".up", "bin"));
  } else {
    dirs.push(path.join(os.homedir(), ".local", "bin"));
    dirs.push(path.join(os.homedir(), ".up", "bin"));
    dirs.push("/usr/local/bin");
    dirs.push("/opt/homebrew/bin");
    dirs.push("/usr/bin");
  }

  const names = isWin && !expanded.toLowerCase().endsWith(".exe")
    ? [`${expanded}.exe`, expanded]
    : [expanded];

  for (const dir of dirs) {
    for (const fileName of names) {
      const candidate = path.join(dir, fileName);
      try {
        if (fs.existsSync(candidate)) return candidate;
      } catch (_) {}
    }
  }
  return expanded;
}

function mapDiagnosticSeverity(sev) {
  switch (sev) {
    case 2:
      return vscode.DiagnosticSeverity.Warning;
    case 3:
      return vscode.DiagnosticSeverity.Information;
    case 4:
      return vscode.DiagnosticSeverity.Hint;
    case 1:
    default:
      return vscode.DiagnosticSeverity.Error;
  }
}

function getWorkspaceRootUri() {
  const folders = vscode.workspace.workspaceFolders;
  if (folders && folders.length > 0) {
    return folders[0].uri.toString();
  }
  return null;
}

class LspClient {
  constructor(name, serverPath, diagCollection, outputChannel, onRestarted, onMissingBinary) {
    this.name = name;
    this.rawServerPath = serverPath;
    this.serverPath = resolveServerBinary(serverPath);
    this.diagCollection = diagCollection;
    this.output = outputChannel;
    this.onRestarted = onRestarted;
    this.onMissingBinary = onMissingBinary;
    this.proc = null;
    this.nextId = 1;
    this.pending = new Map();
    this.syncedUris = new Set();
    this.buffer = Buffer.alloc(0);
    this.ready = false;
    this.stopped = false;
    this.missingBinary = false;
    this.notifiedMissing = false;
    this.consecutiveFailures = 0;
    this.maxRetries = 5;
    this.restartTimer = null;
    this.lastMtimeMs = this.getServerMtime();
    this.watcher = null;
  }

  log(msg) {
    if (this.output) {
      this.output.appendLine(`[${this.name}] ${msg}`);
    }
  }

  getServerMtime() {
    try {
      return fs.statSync(this.serverPath).mtimeMs;
    } catch (_) {
      return 0;
    }
  }

  clearPending() {
    for (const [, p] of this.pending) {
      clearTimeout(p.timer);
      p.resolve(null);
    }
    this.pending.clear();
  }

  clearRestartTimer() {
    if (this.restartTimer) {
      clearTimeout(this.restartTimer);
      this.restartTimer = null;
    }
  }

  start() {
    this.stopped = false;
    this.clearRestartTimer();
    this.buffer = Buffer.alloc(0);
    this.syncedUris.clear();
    this.serverPath = resolveServerBinary(this.rawServerPath);
    this.lastMtimeMs = this.getServerMtime();
    this.log(`starting ${this.serverPath} lsp`);

    let proc;
    try {
      proc = spawn(this.serverPath, ["lsp"], { stdio: ["pipe", "pipe", "pipe"] });
    } catch (err) {
      this.ready = false;
      this.log(`spawn failed: ${err && err.message ? err.message : String(err)}`);
      if (err && err.code === "ENOENT") {
        this.handleMissingBinary();
      }
      return Promise.resolve();
    }

    this.proc = proc;
    proc.stdout.on("data", (chunk) => this.onData(chunk));
    proc.stderr.on("data", (chunk) => {
      const text = chunk.toString("utf8").trim();
      if (text) this.log(`stderr: ${text}`);
    });
    proc.stdin.on("error", () => {});

    proc.on("error", (err) => {
      if (this.proc !== proc) return;
      this.ready = false;
      this.clearPending();
      this.log(`process error: ${err && err.message ? err.message : String(err)}`);
      if (err && err.code === "ENOENT") {
        this.handleMissingBinary();
      }
    });

    proc.on("exit", (code, signal) => {
      if (this.proc !== proc) return;
      this.proc = null;
      this.ready = false;
      this.clearPending();
      this.log(`exited (code=${code}, signal=${signal})`);
      if (this.stopped || this.missingBinary) return;

      this.consecutiveFailures += 1;
      if (this.consecutiveFailures <= this.maxRetries) {
        const delay = Math.min(400 * Math.pow(2, this.consecutiveFailures - 1), 10000);
        this.log(`scheduling restart #${this.consecutiveFailures} in ${delay}ms`);
        this.restartTimer = setTimeout(() => {
          this.restartTimer = null;
          this.restart();
        }, delay);
      } else {
        this.log(`reached max restart attempts (${this.maxRetries}); run "up: Restart Language Server" to retry`);
      }
    });

    if (!this.watcher) {
      this.watcher = setInterval(() => {
        if (this.stopped) return;
        const resolved = resolveServerBinary(this.rawServerPath);
        if (resolved !== this.serverPath) {
          this.serverPath = resolved;
        }
        const m = this.getServerMtime();
        if (this.missingBinary) {
          if (m > 0) {
            this.log(`binary detected at ${this.serverPath}; restarting`);
            this.missingBinary = false;
            this.consecutiveFailures = 0;
            this.restart();
          }
          return;
        }
        if (m && m !== this.lastMtimeMs) {
          this.log(`binary updated on disk; restarting`);
          this.consecutiveFailures = 0;
          this.restart();
        }
      }, 2000);
    }

    return this.request("initialize", {
      processId: process.pid,
      rootUri: getWorkspaceRootUri(),
      capabilities: {
        textDocument: {
          completion: {
            completionItem: {
              snippetSupport: true,
            },
          },
        },
      },
    }, 5000).then((res) => {
      if (res && this.proc === proc) {
        this.notify("initialized", {});
        this.ready = true;
        this.missingBinary = false;
        this.consecutiveFailures = 0;
        const info = res.serverInfo && res.serverInfo.name ? `${res.serverInfo.name} ${res.serverInfo.version || ""}`.trim() : "ready";
        this.log(`initialized (${info})`);
      }
    });
  }

  handleMissingBinary() {
    this.missingBinary = true;
    this.clearRestartTimer();
    if (!this.notifiedMissing && this.onMissingBinary) {
      this.notifiedMissing = true;
      this.onMissingBinary(this.name, this.rawServerPath);
    }
  }

  async setServerPath(newPath) {
    this.rawServerPath = newPath;
    this.missingBinary = false;
    this.notifiedMissing = false;
    this.consecutiveFailures = 0;
    await this.restart();
  }

  async restart() {
    if (this.stopped) return;
    this.clearRestartTimer();
    if (this.proc) {
      const old = this.proc;
      this.proc = null;
      try {
        old.removeAllListeners("exit");
        old.removeAllListeners("error");
        old.kill();
      } catch (_) {}
    }
    this.ready = false;
    this.clearPending();
    this.diagCollection.clear();
    try {
      await this.start();
      if (this.onRestarted) this.onRestarted();
    } catch (_) {}
  }

  stop() {
    this.stopped = true;
    this.clearRestartTimer();
    this.clearPending();
    if (this.watcher) {
      clearInterval(this.watcher);
      this.watcher = null;
    }
    if (this.proc) {
      const old = this.proc;
      this.proc = null;
      try {
        old.removeAllListeners("exit");
        old.removeAllListeners("error");
        this.notify("exit", {});
        old.kill();
      } catch (_) {}
    }
    this.ready = false;
  }

  sendRaw(obj) {
    if (!this.proc || !this.proc.stdin || !this.proc.stdin.writable) return;
    const body = Buffer.from(JSON.stringify(obj), "utf8");
    const header = Buffer.from(`Content-Length: ${body.length}\r\n\r\n`, "utf8");
    try {
      this.proc.stdin.write(Buffer.concat([header, body]));
    } catch (_) {}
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
        const diag = new vscode.Diagnostic(range, d.message, mapDiagnosticSeverity(d.severity));
        diag.source = this.name;
        if (d.code !== undefined) diag.code = d.code;
        return diag;
      });
      this.diagCollection.set(uri, diags);
    }
  }
}

let upClient = null;
let uptransClient = null;

function pickPrimaryClient(doc) {
  if (doc.languageId === "upx") return uptransClient;
  if (doc.languageId === "up") {
    const txt = doc.getText();
    // If a `.up` file uses ES module exports for the web bundler, prefer uptransClient when ready.
    if (/^\s*export\s+/m.test(txt)) {
      return uptransClient && uptransClient.ready ? uptransClient : upClient;
    }
    return upClient;
  }
  return null;
}

function getConfiguredPaths() {
  const upCfg = vscode.workspace.getConfiguration("up");
  const uptransCfg = vscode.workspace.getConfiguration("uptrans");
  const legacyUpxCfg = vscode.workspace.getConfiguration("upx");

  const upServerPath = (upCfg.get("serverPath") || "up").trim() || "up";
  const uptransInspect = uptransCfg.inspect("serverPath");
  const uptransCustom = (uptransInspect && (uptransInspect.workspaceFolderValue || uptransInspect.workspaceValue || uptransInspect.globalValue)) || "";
  const legacyPath = (legacyUpxCfg.get("serverPath") || "").trim();
  const uptransServerPath = (uptransCustom || legacyPath || uptransCfg.get("serverPath") || "uptrans").trim() || "uptrans";

  return { upServerPath, uptransServerPath };
}

function notifyMissingBinary(clientName, binaryPath) {
  const settingKey = clientName === "up" ? "up.serverPath" : "uptrans.serverPath";
  const msg = `The ${clientName} language server binary (${binaryPath}) was not found. Syntax highlighting remains active; install the toolchain or set ${settingKey} for diagnostics and type inference.`;
  vscode.window.showWarningMessage(msg, "Install Guide", "Open Settings").then((choice) => {
    if (choice === "Install Guide") {
      vscode.env.openExternal(vscode.Uri.parse("https://uplang.dev/install"));
    } else if (choice === "Open Settings") {
      vscode.commands.executeCommand("workbench.action.openSettings", settingKey);
    }
  });
}

async function activate(context) {
  const { upServerPath, uptransServerPath } = getConfiguredPaths();

  const output = vscode.window.createOutputChannel("up Language Server");
  const upDiags = vscode.languages.createDiagnosticCollection("up");
  const uptransDiags = vscode.languages.createDiagnosticCollection("uptrans");
  context.subscriptions.push(output, upDiags, uptransDiags);

  let uptransMissingPrompted = false;
  const maybeNotifyUptransMissing = (doc) => {
    if (doc && doc.languageId === "upx" && uptransClient && uptransClient.missingBinary && !uptransMissingPrompted) {
      uptransMissingPrompted = true;
      notifyMissingBinary("uptrans", uptransClient.rawServerPath);
    }
  };

  const syncOpen = (doc) => {
    maybeNotifyUptransMissing(doc);
    const c = pickPrimaryClient(doc);
    if (!c || !c.ready) return;
    c.ensureSynced(doc);
  };

  const syncAllOpen = () => {
    for (const doc of vscode.workspace.textDocuments) {
      syncOpen(doc);
    }
  };

  upClient = new LspClient("up", upServerPath, upDiags, output, syncAllOpen, notifyMissingBinary);
  uptransClient = new LspClient("uptrans", uptransServerPath, uptransDiags, output, syncAllOpen, (name, bin) => {
    const hasUpxOpen = vscode.workspace.textDocuments.some((d) => d.languageId === "upx");
    if (hasUpxOpen && !uptransMissingPrompted) {
      uptransMissingPrompted = true;
      notifyMissingBinary(name, bin);
    }
  });

  await Promise.allSettled([upClient.start(), uptransClient.start()]);
  syncAllOpen();

  const selectors = ["up", "upx"];

  context.subscriptions.push(
    vscode.commands.registerCommand("up.restartLsp", async () => {
      const next = getConfiguredPaths();
      uptransMissingPrompted = false;
      await Promise.allSettled([
        upClient ? upClient.setServerPath(next.upServerPath) : Promise.resolve(),
        uptransClient ? uptransClient.setServerPath(next.uptransServerPath) : Promise.resolve(),
      ]);
      syncAllOpen();
      vscode.window.setStatusBarMessage("up language servers restarted", 3000);
    }),
    vscode.workspace.onDidChangeConfiguration(async (e) => {
      if (e.affectsConfiguration("up.serverPath") && upClient) {
        const next = getConfiguredPaths();
        await upClient.setServerPath(next.upServerPath);
        syncAllOpen();
      }
      if ((e.affectsConfiguration("uptrans.serverPath") || e.affectsConfiguration("upx.serverPath")) && uptransClient) {
        const next = getConfiguredPaths();
        uptransMissingPrompted = false;
        await uptransClient.setServerPath(next.uptransServerPath);
        syncAllOpen();
      }
    }),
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
      for (const c of [upClient, uptransClient]) {
        if (c && c.ready && c.syncedUris.has(u)) {
          c.syncedUris.delete(u);
          c.notify("textDocument/didClose", { textDocument: { uri: u } });
        }
      }
    }),
    vscode.languages.registerHoverProvider(selectors, {
      async provideHover(doc, pos) {
        const primary = pickPrimaryClient(doc);
        const order = primary === upClient ? [upClient, uptransClient] : [uptransClient, upClient];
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
            if (item.documentation) {
              const docVal = typeof item.documentation === "string" ? item.documentation : item.documentation.value;
              if (docVal) ci.documentation = new vscode.MarkdownString(docVal);
            }
            if (item.insertText) {
              ci.insertText = item.insertTextFormat === 2
                ? new vscode.SnippetString(item.insertText)
                : item.insertText;
            }
            return ci;
          });
        },
      },
      "."
    ),
    vscode.languages.registerDefinitionProvider(selectors, {
      async provideDefinition(doc, pos) {
        const primary = pickPrimaryClient(doc);
        const order = primary === upClient ? [upClient, uptransClient] : [uptransClient, upClient];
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
  if (uptransClient) {
    uptransClient.stop();
    uptransClient = null;
  }
}

module.exports = { activate, deactivate };
