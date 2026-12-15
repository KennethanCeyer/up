# Visual Studio Code Extension (`up-lang`)

The official Visual Studio Code extension for `up` (`kennethanceyer.up-lang`, source in [editors/vscode-up](../../editors/vscode-up)) adds language support for `.up`, `.up.d.type`, and `.upx` files. Syntax highlighting works without external binaries, while diagnostics, hover types, inlay hints, completions, and go-to-definition connect directly to `up lsp` and `uptrans lsp`.

## Features

- **Syntax Highlighting**: TextMate grammars (`syntaxes/up.tmLanguage.json` and `syntaxes/upx.tmLanguage.json`) covering `up` keywords, strict PascalCase container types (`List<T>`, `Map<K, V>`, `Array[T|N]`, `Bytes`, `UpFlow<T>`, `Side<T>`), annotations, and `.upx` JSX markup.
- **Diagnostics**: Live syntax and static type errors reported by `up lsp` for native `.up` files and by `uptrans lsp` for `.upx` and web-module `.up` files.
- **Hover Documentation**: Type signatures and builtin documentation on hover.
- **Inlay Type Hints**: Inline inferred types for bindings in `.up` files.
- **Completion**: Dot-triggered member, keyword, and builtin completions.
- **Go to Definition**: Jump to symbol definitions across `.up` and `.upx` modules.
- **Automatic Binary Reload**: Watches the `up` and `uptrans` executables on disk and restarts the language server whenever a binary is rebuilt or upgraded.

## Installing the Extension

Install the `up` toolchain first so `up` (and `uptrans` when working with `.upx` projects) is available for LSP features. See [uplang.dev/install](https://uplang.dev/install) for Windows MSI, macOS DMG, Linux DEB, and tarball installers.

### Option 1: Visual Studio Code Marketplace (Recommended)

Install from the terminal with the `code` CLI:

```bash
code --install-extension kennethanceyer.up-lang
```

Alternatively, open the Extensions view in VS Code (`Ctrl+Shift+X` or `Cmd+Shift+X`), search for `kennethanceyer.up-lang`, and select **Install**.

### Option 2: Prebuilt `.vsix` Package

Each extension release attaches a signed-hash `.vsix` archive to [GitHub Releases](https://github.com/KennethanCeyer/up/releases) under tags named `vscode-v*`. Download the `.vsix` file and install it from the command line:

```bash
code --install-extension up-lang-0.2.0.vsix
```

You can also install the file through the VS Code UI by opening the Command Palette (`Ctrl+Shift+P` or `Cmd+Shift+P`), running `Extensions: Install from VSIX...`, and selecting the downloaded archive.

### Option 3: Local Repository Checkout (Extension Development)

When contributing to the grammar or LSP client in `editors/vscode-up`, link the directory directly into your local VS Code extensions folder:

```bash
git clone https://github.com/KennethanCeyer/up.git
mkdir -p ~/.vscode/extensions
ln -sfn "$(pwd)/up/editors/vscode-up" ~/.vscode/extensions/kennethanceyer.up-lang-0.2.0
```

On Windows PowerShell, copy the folder or create a directory junction instead:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.vscode\extensions" | Out-Null
New-Item -ItemType Junction -Path "$env:USERPROFILE\.vscode\extensions\kennethanceyer.up-lang-0.2.0" -Target "$PWD\up\editors\vscode-up"
```

Run `Developer: Reload Window` from the Command Palette after linking.

## Configuration

By default, the extension probes `PATH` and common installation directories on Linux and macOS (`~/.local/bin`, `~/.up/bin`, `/usr/local/bin`, `/opt/homebrew/bin`, `/usr/bin`) as well as Windows (`%LOCALAPPDATA%\up\bin`, `%ProgramFiles%\up\bin`, `%USERPROFILE%\.local\bin`, `%USERPROFILE%\.up\bin`).

If `up` or `uptrans` is installed in another location, configure custom paths in VS Code `settings.json` (leading `~` is expanded automatically):

```json
{
  "up.serverPath": "~/.local/bin/up",
  "uptrans.serverPath": "~/.local/bin/uptrans"
}
```

| Setting | Default | Description |
| --- | --- | --- |
| `up.serverPath` | `up` | Path to the `up` compiler binary (invoked with `lsp`). |
| `uptrans.serverPath` | `uptrans` | Path to the `uptrans` binary used for `.upx` and web-module `.up` files (invoked with `lsp`). |

The legacy `upx.serverPath` setting remains supported as a deprecated alias for `uptrans.serverPath`. Changing any server path setting restarts the corresponding language server automatically.

## Commands and Troubleshooting

- **Restart Language Servers**: Run `up: Restart Language Server` (`up.restartLsp`) from the Command Palette to reload configuration and restart both `up lsp` and `uptrans lsp`.
- **Missing Binary Warning**: If `up` or `uptrans` is not installed yet, syntax highlighting still works and the extension pauses automatic restarts until the binary appears or `up: Restart Language Server` is invoked.
- **Check Server Logs**: Open the VS Code Output panel (`Ctrl+Shift+U` or `Cmd+Shift+U`) and select **up Language Server** to inspect resolved binary paths, initialization status, and stderr output.
- **Verify CLI Manually**: Confirm the binaries respond in your shell with `up version` and `uptrans version`, and verify `up lsp` starts without errors.

---

## Publishing to Visual Studio Code Marketplace (Maintainers)

This section documents how maintainers package and publish `kennethanceyer.up-lang` to the Visual Studio Code Marketplace and optionally to the Open VSX Registry (for VSCodium, Cursor, Windsurf, and other VS Code derivatives).

### 1. One-Time Marketplace and Publisher Setup

1. Sign in to [Azure DevOps](https://dev.azure.com/) with the Microsoft account that owns the extension publisher and create an organization if you do not have one yet.
2. Create a Personal Access Token (PAT) in Azure DevOps under **User Settings** -> **Personal access tokens** -> **New Token**:
   - **Organization**: select **All accessible organizations**.
   - **Expiration**: choose a rotation period (for example 90 days or 1 year).
   - **Scopes**: select **Custom defined**, click **Show all scopes**, locate **Marketplace**, and enable **Manage**.
   - Copy the generated token immediately; Azure DevOps does not display it again.
3. Open the [Visual Studio Marketplace Management Portal](https://marketplace.visualstudio.com/manage) and create the publisher with ID `kennethanceyer` (matching `"publisher"` in [editors/vscode-up/package.json](../../editors/vscode-up/package.json)).

### 2. Local Packaging and Verification

Before publishing, validate syntax and inspect every file included in the `.vsix` package:

```bash
cd editors/vscode-up
npm run lint
npx --yes @vscode/vsce ls
npx --yes @vscode/vsce package
```

Inspect the generated `up-lang-<version>.vsix` locally by installing it with `code --install-extension up-lang-<version>.vsix`, opening `.up` and `.upx` files, and verifying highlighting, diagnostics, hover types, and `up: Restart Language Server`. Remove the local `.vsix` file once testing finishes.

### 3. Manual Publishing via CLI

Authenticate once with `vsce` using your Azure DevOps PAT, then publish:

```bash
cd editors/vscode-up
npx --yes @vscode/vsce login kennethanceyer
npx --yes @vscode/vsce publish
```

To also publish to the [Open VSX Registry](https://open-vsx.org/), create an access token in your Open VSX account settings, ensure the `kennethanceyer` namespace is created (`npx --yes ovsx create-namespace kennethanceyer -p "$OVSX_PAT"`), and run:

```bash
npx --yes ovsx publish -p "$OVSX_PAT"
```

### 4. Automated Publishing with GitHub Actions

The repository includes [.github/workflows/vscode-publish.yml](../../.github/workflows/vscode-publish.yml) to package, publish, and create a GitHub Release automatically.

1. In GitHub, open **Settings** -> **Secrets and variables** -> **Actions** and add:
   - `VSCE_PAT`: the Azure DevOps PAT with `Marketplace (Manage)` scope.
   - `OVSX_PAT` (optional): an Open VSX access token to mirror releases to Open VSX automatically.
2. Update `"version"` in [editors/vscode-up/package.json](../../editors/vscode-up/package.json) and record the release notes in [editors/vscode-up/CHANGELOG.md](../../editors/vscode-up/CHANGELOG.md).
3. Commit the changes, push to `main`, and push a matching `vscode-v<version>` tag:

```bash
git tag vscode-v0.2.0
git push origin vscode-v0.2.0
```

The workflow checks that the tag matches `package.json`, validates `extension.js`, builds `up-lang-<version>.vsix`, publishes to the Visual Studio Code Marketplace (and Open VSX when `OVSX_PAT` is set), and attaches the `.vsix` package to the GitHub Release.

To test packaging in GitHub Actions without publishing, trigger the **Publish VS Code Extension** workflow manually via **Run workflow** with `dry_run` enabled.
