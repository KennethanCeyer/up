# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.4.1-windows-x86_64.msi` (`72.6 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.4.1-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.4.1-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` with zero external Zig/Clang dependency) or `up-v0.4.1-darwin-x86_64.dmg` (Intel x64, requires `brew install zig` or `brew install llvm@18`).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.4.1-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.4.1-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.4.1-linux-x86_64.deb
```

2. On other Linux distributions (Fedora, Arch, Debian, Ubuntu) or CI containers, use the one-line installer or portable `.tar.gz`:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

3. Verify the standalone compiler and embedded in-process LLVM 18 + LLD 18 backend (zero external `zig`/`clang` needed):

```bash
which up && up version --verbose
up build -O3 hello.up -o hello && ./hello
```

## Release `v0.4.1` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.4.1-darwin-arm64.dmg` | 36.3 MB | `202b6f3a4b4a8012d38a199b79d52e5c570fce0df8e28c80fa2f2690b6002a0e` |
| macOS | Apple Silicon | `up-v0.4.1-darwin-arm64.tar.gz` | 31.5 MB | `a5c1d5660e03e4de862a720824911f0ed8f39f150674e4797897408c315f66fd` |
| macOS | Intel x64 | `up-v0.4.1-darwin-x86_64.dmg` | 3.0 MB | `ed4e7c2c73c4cb7c02f9fc75a5be49c5f3d6672401d4ea5a363b97b01cab6939` |
| macOS | Intel x64 | `up-v0.4.1-darwin-x86_64.tar.gz` | 2.5 MB | `8161e879377e1fb7d04e9a4a60c53dfd100c330cc5b20c27eb974c6184f9df21` |
| Windows | x64 | `up-v0.4.1-windows-x86_64.msi` | 72.6 MB | `3cb58c363af2c1a58e3fee798cefa52931b1884515090d095dff5bf1fe3597e2` |
| Windows | x64 | `up-v0.4.1-windows-x86_64.zip` | 117.4 MB | `94092a87fc85445dd462d34c2a91d64a9724ffc5886a26d7c9a47283628b7769` |
| Linux | x86_64 | `up-v0.4.1-linux-x86_64.deb` | 29.6 MB | `6b656fdf9395d286880c28b8f6647be945108076b22a6160b53dbc36efc04cd0` |
| Linux | x86_64 | `up-v0.4.1-linux-x86_64.tar.gz` | 41.5 MB | `5132e0ae28ec39e67588d251568cb009ab0f78cf782acd0ce473d6e3c4e52785` |
| Linux | ARM64 | `up-v0.4.1-linux-aarch64.deb` | 28.7 MB | `8715dde0c0bd8d1c15fb968640c39f4870654772d5d75ea5a180afcfae67442e` |
| Linux | ARM64 | `up-v0.4.1-linux-aarch64.tar.gz` | 40.9 MB | `7a3f2fc12d73542b331adb8ea71e551b1270b2d41d90c7b83e1276f4604e4d63` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.4.1-windows-x86_64.msi --repo KennethanCeyer/up
```
