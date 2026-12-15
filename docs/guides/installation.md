# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Every release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and a unified `SHA256SUMS.txt` manifest.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## macOS (Apple Silicon & Intel)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/install_macos_dark.webp">
  <source media="(prefers-color-scheme: light)" srcset="../assets/install_macos_light.webp">
  <img alt="macOS up v0.1.0 DMG disk image contents alongside Terminal verification" src="../assets/install_macos_light.webp">
</picture>

1. Download `up-v0.1.0-darwin-arm64.dmg` (Apple Silicon) or `up-v0.1.0-darwin-x86_64.dmg` (Intel).
2. Open the `.dmg` file in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the runtime into `~/.local/share/up/runtime`, and updates `~/.zshrc`.
3. If macOS Gatekeeper prompts on first run, right-click `Install up.command` and select Open, or clear quarantine attributes:

```bash
xattr -dr com.apple.quarantine ~/.local/bin/up
```

4. Open a new Terminal window and verify your installation:

```bash
up version
up build -O3 hello.up -o hello && ./hello
```

Alternatively, install from Terminal in one command:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Windows (64-bit x86_64)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/install_windows_dark.webp">
  <source media="(prefers-color-scheme: light)" srcset="../assets/install_windows_light.webp">
  <img alt="Windows up 0.1.0 MSI installer setup alongside PowerShell verification" src="../assets/install_windows_light.webp">
</picture>

1. Download and run `up-v0.1.0-windows-x86_64.msi`. The setup wizard installs `C:\Program Files\up\bin\up.exe` and `C:\Program Files\up\runtime\*.ll`, adds `bin` to the System `PATH`, and configures `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell or Windows Terminal session and verify:

```powershell
Get-FileHash .\up-v0.1.0-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version
up build -O3 main.up -o app.exe
.\app.exe
```

A portable `up-v0.1.0-windows-x86_64.zip` archive containing `bin/up.exe` and `runtime/` is also published on every release.

## Linux (x86_64 & ARM64)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/install_linux_dark.webp">
  <source media="(prefers-color-scheme: light)" srcset="../assets/install_linux_light.webp">
  <img alt="Linux .deb and .tar.gz package layout alongside bash installation output" src="../assets/install_linux_light.webp">
</picture>

1. On Debian or Ubuntu, download `up-v0.1.0-linux-x86_64.deb` (or `up-v0.1.0-linux-aarch64.deb` for ARM64) and install with `apt`:

```bash
sha256sum -c SHA256SUMS.txt --ignore-missing
sudo apt install ./up-v0.1.0-linux-x86_64.deb
```

2. On other Linux distributions or CI containers, use the one-line installer or portable `.tar.gz`:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

3. Verify the compiler and LLVM 18 backend driver (`zig` 0.13+ or `clang-18`):

```bash
which up && up version
up build -O3 hello.up -o hello && ./hello
```
