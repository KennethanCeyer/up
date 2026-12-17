# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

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
| macOS | Apple Silicon | `up-v0.2.0-darwin-arm64.dmg` | 35.7 MB | `4bab254d94922b75700ae258816f55fd3ae540a7bad7f69b3edc2f50cf985756` |
| macOS | Apple Silicon | `up-v0.2.0-darwin-arm64.tar.gz` | 31.0 MB | `3a7f36e1a8f4d318bba931d67a868d088ca99f9756992545d6b7876058a9b028` |
| macOS | Intel x64 | `up-v0.2.0-darwin-x86_64.dmg` | 2.4 MB | `e415b287c1c9c29c3938f35c1f6ed62f5939e3f5208cc0996ff5c1e85dc9592e` |
| macOS | Intel x64 | `up-v0.2.0-darwin-x86_64.tar.gz` | 1.8 MB | `47b3d7c007c91709ec81c0bb9b9bafe8972cced12b7aeacc6abbaa61dc1201a8` |
| Windows | x64 | `up-v0.2.0-windows-x86_64.msi` | 72.2 MB | `15e773d30d7323068b5f6b56dfee6d84822e1aa006ba7cb303a7e743379bf001` |
| Windows | x64 | `up-v0.2.0-windows-x86_64.zip` | 116.8 MB | `cc1e99793638e6cd289adec6140b176019b6a1731bb20b9a81a9c7b07191a7f2` |
| Linux | x86_64 | `up-v0.2.0-linux-x86_64.deb` | 29.1 MB | `c63ec7613dab617908a318a067d2dcd33d645e44265667d191f3cf794b1c1666` |
| Linux | x86_64 | `up-v0.2.0-linux-x86_64.tar.gz` | 40.8 MB | `8036afe9feb45f057f704236c5303d6fa47e32ed37fc44076618328ec3a99eb5` |
| Linux | ARM64 | `up-v0.2.0-linux-aarch64.deb` | 28.3 MB | `1d76a9962e5faa40a8a6cfda8ba277ad28dcbfb97bdddb0e59296184e1995b88` |
| Linux | ARM64 | `up-v0.2.0-linux-aarch64.tar.gz` | 40.3 MB | `b918a64d91e4f2d2d016ed0d8057d432e3770fdd342dec21c3cbd90fdb8ad323` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.2.0-windows-x86_64.msi --repo KennethanCeyer/up
```
