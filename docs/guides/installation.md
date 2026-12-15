# Installation Guide

`up` ships as native platform installers and portable archives for macOS, Windows, and Linux. Every release package bundles the self-hosted `up` compiler binary alongside its pure LLVM 18 IR runtime (`runtime/*.ll`) and includes GitHub SLSA Build Provenance Attestations.

Download the package for your operating system from the [Downloads page](https://uplang.dev/downloads) or [GitHub Releases](https://github.com/KennethanCeyer/up/releases).

## Windows (64-bit x86_64)

![Actual Windows Setup Wizard screenshot for up Programming Language 0.1.0 MSI installer](../assets/windows_msi_wizard_real.png)

1. Download and run `up-v0.1.0-windows-x86_64.msi` (`1.9 MB`). The branded Setup Wizard installs `C:\Program Files\up\bin\up.exe` and `C:\Program Files\up\runtime\*.ll`, registers `bin` in System `PATH`, and sets `UP_RUNTIME_DIR` automatically.
2. For a per-user installation without administrator privileges, run the PowerShell installer:

```powershell
irm https://raw.githubusercontent.com/KennethanCeyer/up/main/install.ps1 | iex
```

3. Open a new PowerShell window and verify your installation:

```powershell
Get-FileHash .\up-v0.1.0-windows-x86_64.msi -Algorithm SHA256
where.exe up
up version
up build -O3 main.up -o app.exe
.\app.exe
```

## macOS (Apple Silicon & Intel)

1. Download `up-v0.1.0-darwin-arm64.dmg` (Apple Silicon) or `up-v0.1.0-darwin-x86_64.dmg` (Intel).
2. Mount the `.dmg` in Finder and double-click `Install up.command`. It installs `up` into `~/.local/bin/up`, copies the runtime into `~/.local/share/up/runtime`, and updates `~/.zshrc`.
3. If macOS Gatekeeper prompts on first run, right-click `Install up.command` and choose Open, or clear the quarantine attribute:

```bash
xattr -dr com.apple.quarantine ~/.local/bin/up
```

4. Or install directly from Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## Linux (x86_64 & ARM64)

1. On Debian or Ubuntu, download `up-v0.1.0-linux-x86_64.deb` (or `aarch64.deb`) and install with `apt`:

```bash
sudo apt install ./up-v0.1.0-linux-x86_64.deb
```

2. On other Linux distributions or CI containers, use the one-line installer or portable `.tar.gz`:

```bash
curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

3. Verify the compiler and LLVM 18 driver (`zig` 0.13+ or `clang-18`):

```bash
which up && up version
up build -O3 hello.up -o hello && ./hello
```

## Release `v0.1.0` SHA-256 Checksums & Provenance

| Platform | Architecture | File | Size | SHA-256 |
| --- | --- | --- | --- | --- |
| macOS | Apple Silicon | `up-v0.1.0-darwin-arm64.dmg` | 1.8 MB | `45aeef631cdc8b54d1f86d823209c5092b241ea63700b0a0ad68149c3f657659` |
| macOS | Apple Silicon | `up-v0.1.0-darwin-arm64.tar.gz` | 1.3 MB | `aeabd0d9d937bc7caa0096d577a5618601879c085ccc51ce44f75b6648fa3452` |
| macOS | Intel x64 | `up-v0.1.0-darwin-x86_64.dmg` | 2.1 MB | `49229d3fde74c17e4c6b2fa0a3f07079dc50e37aa5881b7681688ce5b309c931` |
| macOS | Intel x64 | `up-v0.1.0-darwin-x86_64.tar.gz` | 1.6 MB | `d3ce2346bc40233ddf852ccea488b2594d30e87b007888de67474660059bc2d8` |
| Windows | x64 | `up-v0.1.0-windows-x86_64.msi` | 1.9 MB | `3409e3c059fcd98c9f1bf37f58e31cd4e999acfec27ec2fbcb3fb8114cd23383` |
| Windows | x64 | `up-v0.1.0-windows-x86_64.zip` | 1.5 MB | `f3bcc26c201e156891d91d68a5f5dc5f4e2f4bd3ba8df870cd0c1702b9f4b7d7` |
| Linux | x86_64 | `up-v0.1.0-linux-x86_64.deb` | 1.2 MB | `b6e83845530fba4fd6ea8aa4b3791e15a8e2cec9c677eb097f22bd092a3124e9` |
| Linux | x86_64 | `up-v0.1.0-linux-x86_64.tar.gz` | 1.5 MB | `97403b76e7d096600e634febe54155a18da9981a50e2fb3d7ba78bc0a0ea8d6c` |
| Linux | ARM64 | `up-v0.1.0-linux-aarch64.deb` | 1.1 MB | `dec5748db9a24f649e5f68c17448e982aa2552a4453a8879cc083ed0716b30bd` |
| Linux | ARM64 | `up-v0.1.0-linux-aarch64.tar.gz` | 1.3 MB | `4bec9476c36fc910b66afc831ff024c952f826c3996bcb98e684ade08cc8838a` |

Verify cryptographic GitHub SLSA provenance on any downloaded artifact:

```bash
gh attestation verify up-v0.1.0-windows-x86_64.msi --repo KennethanCeyer/up
```

## Code signing policy

Free code signing provided by [SignPath.io](https://signpath.io/), certificate by [SignPath Foundation](https://signpath.org/).

- **Committers and reviewers**: [@KennethanCeyer](https://github.com/KennethanCeyer)
- **Approvers**: [@KennethanCeyer](https://github.com/KennethanCeyer)
- **Privacy policy**: This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it.
