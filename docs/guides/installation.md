# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64-bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.2.0-windows-x86_64.msi` (`71.9 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.2.0-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.2.0-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` with zero external Zig/Clang dependency) or `up-v0.2.0-darwin-x86_64.dmg` (Intel x64, requires `brew install zig` or `brew install llvm@18`).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.2.0-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.2.0-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.2.0-linux-x86_64.deb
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

## Release `v0.2.0` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.2.0-darwin-arm64.dmg` | 36.0 MB | `e5843af32ab32e917c22a95b3f27415801adb22e09a254306dcacd400f72b3b9` |
| macOS | Apple Silicon | `up-v0.2.0-darwin-arm64.tar.gz` | 30.8 MB | `d409f314e80e4b6d6a87e43ae7f664a5ff70f9f0196e84c2b06b408cc8951ff0` |
| macOS | Intel x64 | `up-v0.2.0-darwin-x86_64.dmg` | 2.2 MB | `985e8c88702a103689cddb43f9a59b9c00bc55ae14c6cde4585c9e913531ad3b` |
| macOS | Intel x64 | `up-v0.2.0-darwin-x86_64.tar.gz` | 1.6 MB | `9a961ae062774730e84384af1a99255981301395e5a867d6530be16535925456` |
| Windows | x64 | `up-v0.2.0-windows-x86_64.msi` | 71.9 MB | `47af541d471e38a330a1b841ee21438c0fe737faee86bd1ac17961a28ec80ee4` |
| Windows | x64 | `up-v0.2.0-windows-x86_64.zip` | 116.5 MB | `6f282bb2b25a52d9470d7e347f29c37b8f5526035b50eb1453b2d2442fe6613b` |
| Linux | x86_64 | `up-v0.2.0-linux-x86_64.deb` | 28.9 MB | `b413b999020e646877e6a2fb3c002b77b77b91076cf6f670204c7f272107de47` |
| Linux | x86_64 | `up-v0.2.0-linux-x86_64.tar.gz` | 40.5 MB | `80a3bb61e36d62a7a9ab8eed5cd16a9c75b4935b20854d87a0890617da4a1c72` |
| Linux | ARM64 | `up-v0.2.0-linux-aarch64.deb` | 28.1 MB | `ba2c5ef37dc22f4188b403c43f6c10a5798607a6940d09ad4ef0abea2b497b1e` |
| Linux | ARM64 | `up-v0.2.0-linux-aarch64.tar.gz` | 40.0 MB | `95c643ebb0505a8727a5afb5f5e67ac8457f879080c867cc236a2932fe5aba2f` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.2.0-windows-x86_64.msi --repo KennethanCeyer/up
```
