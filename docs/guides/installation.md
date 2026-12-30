# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.5.15-windows-x86_64.msi` (`73.4 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.5.15-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.5.15-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` plus standalone `native-o0` with zero external Clang/LLVM dependency) or `up-v0.5.15-darwin-x86_64.dmg` (Intel x64; install `brew install llvm@18` or use system `clang` for native x86-64 Mach-O compilation).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.5.15-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.5.15-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.5.15-linux-x86_64.deb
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

## Release `v0.5.15` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.5.15-darwin-arm64.dmg` | 37.3 MB | `2a8bfca83b19cb69ef015e606f891a39162335c42f4fb495092eae1c54fde7b3` |
| macOS | Apple Silicon | `up-v0.5.15-darwin-arm64.tar.gz` | 32.4 MB | `c44c196309937813527ab21c04211edfea5f2228bc258f102aa13af065431e27` |
| macOS | Intel x64 | `up-v0.5.15-darwin-x86_64.dmg` | 4.7 MB | `e93717b3c33499faebd04602df1d0d6db80776e025927a1acdf81052641038f1` |
| macOS | Intel x64 | `up-v0.5.15-darwin-x86_64.tar.gz` | 3.5 MB | `e5570720119797001ec84197a02e0f116a465f2ca311bbb3f19d88e6fff394a0` |
| Windows | x64 | `up-v0.5.15-windows-x86_64.msi` | 73.4 MB | `82bbee8c75663136fd7f19f25c38f0140ad37f3451099b1d84f9b1d129be03fff` |
| Windows | x64 | `up-v0.5.15-windows-x86_64.zip` | 118.5 MB | `91c4edeaf5ade441996db2b2f40b38557b30e8c4cc98de05b2f2425f94b120812` |
| Linux | x86_64 | `up-v0.5.15-linux-x86_64.deb` | 30.4 MB | `37e8159a8cf17a76b1d007041b514dc8658ee09ab92e4abf1b4ab34c8e16bf08` |
| Linux | x86_64 | `up-v0.5.15-linux-x86_64.tar.gz` | 42.6 MB | `beaa887acf864b9ea62207b1869b94afadf9763620b611340b9abb068d277e0d` |
| Linux | ARM64 | `up-v0.5.15-linux-aarch64.deb` | 29.4 MB | `d74abb206aea2d3a92782411af532f4c2db2375a2dc16c76552653586a1dc37f` |
| Linux | ARM64 | `up-v0.5.15-linux-aarch64.tar.gz` | 41.8 MB | `a85a14fef20d64a6fc6aa0c96e7d6691f007cb4e262744ce4fc00a915a046e79` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.5.15-windows-x86_64.msi --repo KennethanCeyer/up
```
