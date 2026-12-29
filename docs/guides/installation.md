# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.4.2-windows-x86_64.msi` (`72.7 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.4.2-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.4.2-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` with zero external Zig/Clang dependency) or `up-v0.4.2-darwin-x86_64.dmg` (Intel x64, standalone native `-O0` built in; optional `brew install llvm@18` for `-O2`/`-O3`).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.4.2-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.4.2-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.4.2-linux-x86_64.deb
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

## Release `v0.4.2` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.4.2-darwin-arm64.dmg` | 36.1 MB | `c88bab336e08f97e184231d973c1fc9769f31d5f62f40b38557b30e8c4cc98de` |
| macOS | Apple Silicon | `up-v0.4.2-darwin-arm64.tar.gz` | 31.6 MB | `184468d7e57ef0263b90ac37e29a8d03b8a0b62644129a43d869216011e3d27f` |
| macOS | Intel x64 | `up-v0.4.2-darwin-x86_64.dmg` | 3.2 MB | `a8492c1ee1d55130eb67402a93140dd99de653e8620503b3576c560b05ee39a5` |
| macOS | Intel x64 | `up-v0.4.2-darwin-x86_64.tar.gz` | 2.6 MB | `fa061e478ec6a18bfda4ece9ca086c2c83f2c416daa8c9a3c301fd27e908f4b0` |
| Windows | x64 | `up-v0.4.2-windows-x86_64.msi` | 72.7 MB | `b5468d439592e4b659cb4c9a5e939410ad37f3451099b1d84f9b1d129be03fff` |
| Windows | x64 | `up-v0.4.2-windows-x86_64.zip` | 117.5 MB | `cccd559a4586ae29836195be14c82f0ca38b8e3bb024bbf5274e9c4245cbfd90` |
| Linux | x86_64 | `up-v0.4.2-linux-x86_64.deb` | 29.7 MB | `cf2b8b63392c3c9d1b173ae9af750ba1b76494aeb88a528346a8a95bffd499b9` |
| Linux | x86_64 | `up-v0.4.2-linux-x86_64.tar.gz` | 41.6 MB | `474f242aa0eb45805c885e0eb1220746e6c84098eb4ba533e8f9bb3f7077ec9b` |
| Linux | ARM64 | `up-v0.4.2-linux-aarch64.deb` | 28.8 MB | `8a7931ff2f8a489b308e3d8b881869f448e485028f6a392a6c20aeca5f9c6b1a` |
| Linux | ARM64 | `up-v0.4.2-linux-aarch64.tar.gz` | 41.0 MB | `f7fe501eb2bbbb770059cd70082d29317dce403d45b8acd81ed23988aa4f841c` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.4.2-windows-x86_64.msi --repo KennethanCeyer/up
```
