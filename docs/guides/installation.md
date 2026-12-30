# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Starting with `v0.2.0`, every primary release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and the **embedded in-process LLVM 18 + LLD 18 backend** (`libup_llvm.{so,dylib}` / `LLVM-C.dll` + `lld-link.exe`), so no separate `zig` or `clang-18` installation is required. Every artifact includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64 bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.5.17-windows-x86_64.msi` (`73.4 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe`, `C:\Program Files\up\lib\` (`LLVM-C.dll` + `lld-link.exe`), and `C:\Program Files\up\runtime\`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation (zero Zig or MinGW required):

```powershell
Get-FileHash .\up-v0.5.17-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version --verbose
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.5.17-darwin-arm64.dmg` (Apple Silicon, macOS 14+, bundles embedded `libup_llvm.dylib` plus standalone `native-o0` with zero external Clang/LLVM dependency) or `up-v0.5.17-darwin-x86_64.dmg` (Intel x64; install `brew install llvm@18` or use system `clang` for native x86-64 Mach-O compilation).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the LLVM 18 IR runtime and embedded backend into `~/.local/share/up/`, clears download quarantine attributes on the installed files, and idempotently adds `~/.local/bin` to `~/.zshrc`.
3. If macOS Gatekeeper prompts when opening the downloaded `.dmg` or `Install up.command`, right-click `Install up.command` and choose Open, or clear the quarantine attribute before opening:

```bash
/usr/bin/xattr -dr com.apple.quarantine ~/Downloads/up-v0.5.17-darwin-arm64.dmg
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.5.17-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.5.17-linux-x86_64.deb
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

## Release `v0.5.17` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.5.17-darwin-arm64.dmg` | 37.3 MB | `6a9d0181a3abf644d9533eecc9814dd09ecf07c60661360548f9bde395a628fd` |
| macOS | Apple Silicon | `up-v0.5.17-darwin-arm64.tar.gz` | 32.5 MB | `54b5700f47004e420ce45d996c619f191b3ff4c805f33084389bb21ca88eddfc` |
| macOS | Intel x64 | `up-v0.5.17-darwin-x86_64.dmg` | 4.7 MB | `edfac49aaa8ed42e2cf60567f12d97763314230b77cc3677717ac1b9d868c171` |
| macOS | Intel x64 | `up-v0.5.17-darwin-x86_64.tar.gz` | 3.5 MB | `edc5add5c2975780a9380c02824b41ec585037606a1ea2739726079300a4ebb0` |
| Windows | x64 | `up-v0.5.17-windows-x86_64.msi` | 73.4 MB | `7ba215c360945f0fd2f2ab942b1cc521e76402651e6b01a6c3c499a5ecc04b9f` |
| Windows | x64 | `up-v0.5.17-windows-x86_64.zip` | 118.6 MB | `20f530a332d345ce5e4c6b4ea9e227070dbf9b30ab99ffef8f42f5f5235a968a` |
| Linux | x86_64 | `up-v0.5.17-linux-x86_64.deb` | 30.4 MB | `a8013d1829c1012f0a74b067cefbeb7a4667cf40323aef5ffaff6e27fef710f9` |
| Linux | x86_64 | `up-v0.5.17-linux-x86_64.tar.gz` | 42.6 MB | `2530f818cd7e2dfca0ee196be9180df59e0886e6415711713c9ce6260cbb039a` |
| Linux | ARM64 | `up-v0.5.17-linux-aarch64.deb` | 29.5 MB | `f27fcc9bad31ae184c9f3d7910cfa8b759c9f376fa7db53717466518263aa8e8` |
| Linux | ARM64 | `up-v0.5.17-linux-aarch64.tar.gz` | 41.8 MB | `70ee4df2e92f6ac5c8287970bd84a9d1e4997d8958e5bd874a2bc58185ef8432` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.5.17-windows-x86_64.msi --repo KennethanCeyer/up
```
