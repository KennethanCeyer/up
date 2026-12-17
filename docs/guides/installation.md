# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.3.0-windows-x86_64.msi` (`72.4 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.3.0-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.3.0-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` with zero external Zig/Clang dependency) or `up-v0.3.0-darwin-x86_64.dmg` (Intel x64, requires `brew install zig` or `brew install llvm@18`).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.3.0-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.3.0-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.3.0-linux-x86_64.deb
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

## Release `v0.3.0` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.3.0-darwin-arm64.dmg` | 36.0 MB | `97defd6b5bde2551422bd46518be12810aadce1e12b820e34de200a5e3ff4dcd` |
| macOS | Apple Silicon | `up-v0.3.0-darwin-arm64.tar.gz` | 31.2 MB | `154efd1ad56e56c494e011fa12b6b14d2649cc0d89df8f7504b1e67c51baf34f` |
| macOS | Intel x64 | `up-v0.3.0-darwin-x86_64.dmg` | 2.8 MB | `35e20923aa5d76de9f6b1b04b86b75723474cff08302b4d7541bd9b588db206b` |
| macOS | Intel x64 | `up-v0.3.0-darwin-x86_64.tar.gz` | 2.1 MB | `30b23a6e6d3121ddb6f91ff67d16a5bbb518ba6f0ec0121f7866d9f78e33cdb5` |
| Windows | x64 | `up-v0.3.0-windows-x86_64.msi` | 72.4 MB | `2017bd466333752ae8297b0ba4e62840ad1e8eabc4f8747ed499b6fc90156bc5` |
| Windows | x64 | `up-v0.3.0-windows-x86_64.zip` | 117.1 MB | `4817709d3bc665d4dccf280339d9e351f02815c238ec3f0a30f2b76fb4098649` |
| Linux | x86_64 | `up-v0.3.0-linux-x86_64.deb` | 29.4 MB | `263213a4041345d971e67699c3ff5106fa198e715849e5ba05f6f15f721ab95d` |
| Linux | x86_64 | `up-v0.3.0-linux-x86_64.tar.gz` | 41.1 MB | `8e87e5d0265a94d3fe6484a5f822138a05407a4defc3e1415bf4827c86e78e3b` |
| Linux | ARM64 | `up-v0.3.0-linux-aarch64.deb` | 28.5 MB | `2e7cd59c9346a8059da0a5699c91666424e5fc9cdfea7139e70ad2d216da3c32` |
| Linux | ARM64 | `up-v0.3.0-linux-aarch64.tar.gz` | 40.6 MB | `aa7467b334761fd12d28395946a7e23eb55af4e45f71e26e587cc15a05b663be` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.3.0-windows-x86_64.msi --repo KennethanCeyer/up
```
