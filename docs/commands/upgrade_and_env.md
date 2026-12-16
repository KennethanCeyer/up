# Upgrading, Version Pinning & Environment Configuration (`up`)

Because `up` is a compiler and build toolchain used in terminals, IDEs, and CI/CD pipelines, **`up` never emits unsolicited auto-update banners** or phones home during normal runs (`up build`, `up run`, `up test`, etc.). Instead, `up` provides clean, first-class commands for upgrading, side-by-side multi-version installs, per-project version pinning, and per-environment shell configuration.

<p align="center">
  <img src="../assets/upgrade-env-demo.svg" width="820" alt="up compiler upgrade, version pinning, and env configuration demo" />
</p>

## 1. Installing & Upgrading Compiler Toolchains (`up upgrade`)

Every installed release is stored cleanly side-by-side in `$UP_HOME/versions/<version>/` (containing its matching `bin/up`, LLVM 18 IR `runtime/`, and embedded `lib/` backend):

```bash
# Check if a newer release is available (no files modified)
up upgrade --check

# Upgrade to the latest release (downloads archive, verifies SHA256SUMS.txt, installs bin + runtime + lib)
up upgrade

# Preview planned download URL and install paths
up upgrade --dry-run

# Install an older or pinned version side-by-side without changing global default
up upgrade 0.1.0 --no-default

# Switch instantly between already-installed local versions (zero network calls)
up upgrade 0.2.0

# Upgrade and pin .up-version in the current project at the same time
up upgrade 0.2.0 --pin

# List all locally installed versions
up upgrade --list
```

## 2. Per-Project & Per-Environment Pinning (`up pin`)

`up` resolves which toolchain version to use in strict, transparent precedence order:

1. **`UP_VERSION`** environment variable (highest priority — ideal for CI jobs, Docker, or temporary overrides)
2. **`.up-version`** file (searched upward from the current working directory)
3. **`upkg.toml`** `[toolchain]` table (`up = "0.2.0"`)
4. **Global default** (`$UP_HOME/default`)
5. **Running binary fallback**

```bash
# Show the active resolved version, its source, binary path, and runtime directory
up pin

# Pin this project using .up-version
up pin 0.2.0

# Pin this project inside upkg.toml ([toolchain] up = "0.2.0")
up pin --toml 0.2.0

# Set the global default toolchain version
up pin --global 0.2.0

# Clear local or global pins
up pin --unset
up pin --global --unset
```

### Example `upkg.toml` Toolchain Pinning

```toml
[package]
name = "my-service"
version = "1.0.0"

[toolchain]
up = "0.2.0"
upx = "0.1.0"
```

## 3. Per-Environment Shell Configuration (`up env`)

`up env` configures `UP_HOME`, `UP_VERSION`, `UP_RUNTIME_DIR`, and `PATH` for any shell or container environment:

```bash
# Inspect active version, pin source, runtime dir, and installed versions
up env

# Export environment variables into the current shell
eval "$(up env --export)"                      # auto-detects bash/zsh/sh/fish/pwsh
eval "$(up env --version 0.1.0 --shell bash)"  # switch shell to a specific version
up env --shell fish | source                   # Fish shell
up env --shell pwsh | Invoke-Expression        # PowerShell
up env --shell dotenv > .env                   # .env file for Docker / direnv

# Install a lightweight auto-switching POSIX shim into ~/.local/bin/up
up env --install-shim

# Print exact resolved binary path or structured JSON
up env --which
up env --list
up env --json
```

## 4. Installer Flags (`install.sh` / `install.ps1`)

Both `install.sh` and `install.ps1` populate `$UP_HOME/versions/<ver>/` automatically and support pinning and shim installation directly:

```bash
# Install a specific version and pin the current directory
UP_VERSION=0.2.0 UP_PIN=1 curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh

# Install with the version-aware auto-switching shim
UP_SHIM=1 curl -fsSL https://raw.githubusercontent.com/KennethanCeyer/up/main/install.sh | sh
```

## 5. Environment Variables

| Variable | Description |
| --- | --- |
| `UP_VERSION` | Force a specific `up` compiler version in the current shell/CI step. |
| `UP_HOME` | Override versioned toolchain root (default: `~/.local/share/up` on Unix, `%LOCALAPPDATA%\up` on Windows). |
| `UP_INSTALL_DIR` | Override active binary/shim directory (default: `~/.local/bin`). |
| `UP_RUNTIME_DIR` | Override LLVM 18 IR runtime directory (automatically set by `up env --export` and shim). |
| `UP_NO_AUTO_DISPATCH=1` | Disable automatic delegation to a different locally installed pinned version. |
