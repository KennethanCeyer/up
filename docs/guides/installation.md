# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.4.0-windows-x86_64.msi` (`72.6 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.4.0-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.4.0-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` with zero external Zig/Clang dependency) or `up-v0.4.0-darwin-x86_64.dmg` (Intel x64, requires `brew install zig` or `brew install llvm@18`).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.4.0-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.4.0-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.4.0-linux-x86_64.deb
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

## Release `v0.4.0` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.4.0-darwin-arm64.dmg` | 36.3 MB | `bcc83d0e1881fd94255aaff34795cba5a7127fba541f34abc7fd3e6bc3f81c82` |
| macOS | Apple Silicon | `up-v0.4.0-darwin-arm64.tar.gz` | 31.5 MB | `52c1ab687055a5820294f80c358d196d1517b3735dddba4239df6c72479d6e93` |
| macOS | Intel x64 | `up-v0.4.0-darwin-x86_64.dmg` | 3.0 MB | `a1206b0169ec0b8191d6b67660e6bdea4f262b624a3729d950be133a0df6fc48` |
| macOS | Intel x64 | `up-v0.4.0-darwin-x86_64.tar.gz` | 2.5 MB | `4e8d172e52fe42195243d3d86386ac07cdb1a750107f42858bde8d0cd8df2880` |
| Windows | x64 | `up-v0.4.0-windows-x86_64.msi` | 72.6 MB | `a4b8d59ae244ed9fcb2a0cdcd5e395012694b6f0520e76d9dc038c5697186ae5` |
| Windows | x64 | `up-v0.4.0-windows-x86_64.zip` | 117.4 MB | `2322d08dce4149da878a046f73a6f508f31b7a2d4298526286331a39f5ba33db` |
| Linux | x86_64 | `up-v0.4.0-linux-x86_64.deb` | 29.6 MB | `759583cb3243a181af6d457ea212b5600ff67e72989c1d70eb1298e605bc812c` |
| Linux | x86_64 | `up-v0.4.0-linux-x86_64.tar.gz` | 41.5 MB | `32cbe2ff442fbcee1455a914feee6780720eed11fc5dfc8f3bab8604ea91b7b1` |
| Linux | ARM64 | `up-v0.4.0-linux-aarch64.deb` | 28.7 MB | `743e4cdecf20d88e5e728b51f4761327604647b90dba06a774aa765d108f0d1c` |
| Linux | ARM64 | `up-v0.4.0-linux-aarch64.tar.gz` | 40.9 MB | `dc969c2519ced81c44725ebae08331b5717b146d0d42333ac1dfe93b19dfdada` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.4.0-windows-x86_64.msi --repo KennethanCeyer/up
```
