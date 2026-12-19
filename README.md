<table>
  <tr>
    <td><img src="https://raw.githubusercontent.com/wispsy/immunity/main/docs/assets/immunity-avatar.png" width="75" alt="" /></td>
    <td>
      <h1>immunity</h1>
      <a href="https://github.com/wispsy/immunity/commits/main/"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fapi.github.com%2Frepos%2Fwispsy%2Fimmunity%2Fcommits%2Fmain%2Fstatus&amp;query=%24.statuses%5B%3F(%40.context%3D%3D%22Private%20runner%20qualification%22)%5D.state&amp;label=CI%20%F0%9F%8D%91" alt="CI 🍑" /></a>
      <a href="https://pypi.org/project/immunity/"><img src="https://img.shields.io/pypi/v/immunity?label=pypi" alt="pypi" /></a>
      <a href="https://www.python.org/downloads/"><img src="https://img.shields.io/badge/python-3.11%2B-blue" alt="python 3.11+" /></a>
    </td>
  </tr>
</table>


**Immunity** is an ahead-of-time (AOT) compiled Zsh plugin manager written in Python.

It combines Python's rich concurrency ecosystem (`asyncio`) for parallel cloning, updates, and lock resolution while keeping Python out of the shell startup path. Instead of executing Python each time an interactive shell launches, Immunity compiles your plugins into a single, clean static `.zsh` script sourced directly by your shell.

---

## Key Features

- **Ahead-of-Time (AOT) Compilation**: Zsh sources the generated `.zsh` script directly.
- **Concurrent Git Operations**: Parallel shallow cloning and rebase pulls via `asyncio`.
- **Standards Compliant**: Full support for Zsh plugin standards (`.plugin.zsh`, `init.zsh`, themes, autoload/completions directories).
- **Deterministic Lockfiles**: Generates `plugins.lock.json` recording commit SHAs so installations can select the same plugin revisions.
- **Zero Runtime Dependencies**: Written entirely with Python's standard library. No third-party packages required.
- **Flexible Directives**: Supports branch/tag pinning (`@v1.0.0`), subpaths (`path:subdir`), deferral (`defer:2`), custom entrypoints (`pick:init.zsh`), and completions (`kind:fpath`).

---

## Quickstart

### 1. Installation

Install Immunity with Homebrew, the shell installer, or pip.

#### Option 1: Homebrew Tap (`wispsy/homebrew-tap`)

Install Immunity via the official [Wispsy Homebrew tap](https://github.com/wispsy/homebrew-tap):

```bash
# Add the tap
brew tap wispsy/tap

# Install the CLI formula (isolated Python environment)
brew install immunity
```

#### Option 2: Shell installer

On macOS and Linux, install with Python 3.11 or newer. The installer links
`immunity` under `~/.local/bin`. Set `PYTHON` to select another interpreter.

```sh
curl -fsSL https://raw.githubusercontent.com/wispsy/immunity/main/install.sh | sh
```

#### Option 3: PyPI (`uv` / `pip`)

Immunity runs on Python 3.11+ with zero external runtime dependencies:

```bash
# Using uv (recommended)
uv tool install immunity

# Or via pip
python -m pip install immunity
```

### 2. Define Plugins (`~/.zsh_plugins.txt`)

Create `~/.zsh_plugins.txt` with your desired plugins:

```text
# Syntax highlighting & suggestions
zsh-users/zsh-syntax-highlighting
zsh-users/zsh-autosuggestions
zsh-users/zsh-history-substring-search

# Prompts & Themes
romkatv/powerlevel10k@v1.20.0

# Completions
zsh-users/zsh-completions kind:fpath
```

### 3. Compile

Run the Immunity compiler:

```bash
immunity compile
```

This concurrently fetches any missing plugins, indexes completions into `fpath`, discovers entrypoint scripts, and outputs `~/.zsh_plugins.zsh` along with `~/.zsh_plugins.lock.json`.

### 4. Wire up `.zshrc`

Add the following to your `~/.zshrc`:

```zsh
# Source statically compiled plugins if present
if [[ -f ~/.zsh_plugins.zsh ]]; then
  source ~/.zsh_plugins.zsh
fi

# Initialize completions after fpath has been configured
autoload -Uz compinit && compinit

# Alias for easy recompilation
alias immunity-update="immunity compile"
```

You can also run `immunity init` to generate this template automatically.

---

## Command Reference

| Command | Description |
| :--- | :--- |
| `immunity compile` | Compile configured plugins into static `.zsh` file and lockfile. |
| `immunity update` | Pull latest updates for all plugins and recompile static file. |
| `immunity bundle <repos...>` | Ad-hoc compilation of plugins passed as arguments or via stdin. |
| `immunity lock` | Generate or refresh `plugins.lock.json` with commit SHAs. |
| `immunity clean` | Remove cached plugins no longer referenced in your specification. |
| `immunity init` | Print shell integration snippet for `~/.zshrc`. |

---

## Directives & Syntax

In your plugins file:

```text
# Shorthand GitHub repo
zsh-users/zsh-autosuggestions

# Pin specific branch or tag
romkatv/powerlevel10k@v1.20.0

# Subdirectory inside repository
ohmyzsh/ohmyzsh path:plugins/git

# Add to fpath without sourcing an init script
zsh-users/zsh-completions kind:fpath

# Explicit entrypoint file
zsh-users/zsh-history-substring-search pick:zsh-history-substring-search.zsh

# Deferred loading with zsh-defer
zsh-users/zsh-syntax-highlighting defer:2
```

---

## Documentation

Full documentation is available in the `docs/` folder:

- [Architecture & Overview](docs/index.md)
- [Installation Guide](docs/installation.md)
- [CLI Reference](docs/cli.md)
- [Specification Format & Directives](docs/specification.md)
- [Zsh Integration Manual](docs/zsh-integration.md)

---

## License

MIT © [Wispsy](https://github.com/wispsy)

## Development

Use Python 3.14 with [Evok](https://github.com/wispsy/evok) 0.8.0 and
Evok Build 0.2.0 for development.
The `native` dependency group pins Peaches 0.7.0.

```shell
ev install --group native
ev exec peaches verify
ev build
```

The native Linux CI job replays the committed lock, compares test outcomes and
identities with the reference runner, and installs the wheel and source
distribution in separate environments. Independent CI uses standard-library unittest suite
and exercises the Python 3.11 runtime floor. See [changes for the next release](CHANGELOG.md).
