# AGENTS.md

Instructions for AI coding agents working in this repository.

## Project Overview

Cross-platform dotfiles managed with **chezmoi**, prioritizing **Windows** first and expanding to **Linux** and **macOS**.
The repository root is the chezmoi source directory (no `.chezmoiroot`).

## Repository Structure

- `.chezmoi.toml.tmpl` — OS/distro (`osid`) and arch detection, plus Windows `pwsh` shell config for `chezmoi cd`
- `.chezmoidata/packages.yaml` — Declarative cross-platform package definitions (Arch, Debian, Rocky, macOS, Windows)
- `.chezmoiignore` — Excludes repo-only files and OS-specific paths/scripts from target deployment
- `.chezmoiscripts/` — `run_onchange_before_install-packages.{sh,ps1}.tmpl` scripts triggered when the current OS/distro's package list changes
- `.gitattributes` — Enforces `LF` by default and `CRLF` for `.bat`, `.cmd`, `.ps1`, `.ps1.tmpl`
- `dot_config/nvim/` — Neovim config source (`~/.config/nvim` across OSes, symlinked from `%LOCALAPPDATA%\nvim` on Windows)
- `AppData/Local/symlink_nvim.tmpl` — Windows symlink (`~/AppData/Local/nvim` -> `~/.config/nvim`)
- `dot_config/tmux/` — Linux tmux config (`~/.config/tmux/tmux.conf`)
- `dot_config/yazi/` — Yazi config source (`~/.config/yazi` across OSes, symlinked from `%AppData%\yazi\config` on Windows)
- `AppData/Roaming/yazi/symlink_config.tmpl` — Windows symlink (`~/AppData/Roaming/yazi/config` -> `~/.config/yazi`)

## Commands

Run these commands from the repository root (or via `chezmoi` on a local machine):

```bash
# Sync with remote before making or pushing changes
git fetch origin
git pull --rebase origin main

# Preview / apply chezmoi changes
chezmoi diff
chezmoi apply

# Verify Neovim Lua syntax (when nvim is available)
nvim --headless "+lua require('config')" +qa

# Verify tmux configuration in an isolated server (when tmux is available)
tmux -L test -f dot_config/tmux/tmux.conf new-session -d \; kill-server
```

## Conventions

### Chezmoi & Cross-Platform
- Add any new repository-only files (docs, license, agent configs) to `.chezmoiignore`.
- Do not blanket-ignore `.config/**` on Windows; many CLI/TUI tools (including Neovim via `AppData/Local/symlink_nvim.tmpl`) use `~/.config` on Windows. Ignore only specific subpaths when an app differs by OS.
- Neovim configuration lives under `dot_config/nvim/` (`~/.config/nvim`) and is shared on Windows via `AppData/Local/symlink_nvim.tmpl` (`~/AppData/Local/nvim` -> `~/.config/nvim`) instead of duplicating files.

### Neovim (`dot_config/nvim/`)
- **Entry point**: `init.lua` calls `require("config")`.
- **Load order** (`lua/config/init.lua`):
  1. `config.globals` **must** load first so `vim.g.mapleader` and `vim.g.maplocalleader` are set before any keymaps or plugins.
  2. `config.options` loads next.
  3. `config.keymaps` and `config.ui` load next.
  4. `plugins` loads next via native `vim.pack.add()`.
  5. `config.lsp` loads after `plugins` so `nvim-lspconfig`'s `lsp/*.lua` definitions are on the runtimepath before `vim.lsp.config()` / `vim.lsp.enable()`.
- **`lua/config/globals.lua`**: Uses `vim.g` (`local g = vim.g`) for leader keys and `netrw` variables (`g:netrw_*`, `g:loaded_netrw*`). Keep commented-out `netrw` reference entries intact; uncomment and edit in place.
- **`lua/config/options.lua`**: Uses `vim.opt` (`local opt = vim.opt`) and lists all `:h option-list` (`quickref.txt`) options in **alphabetical order** with defaults commented out. Do not remove or reorder commented-out reference entries; uncomment and edit in place.
- **`lua/plugins/init.lua`**: Uses Neovim 0.12+ native package manager `vim.pack.add()` (no external plugin manager), with `nvim-pack-lock.json` tracked in Git.
- **`lua/config/lsp.lua`**: Uses `mason.nvim` with `PATH = "append"` (system-first hybrid: prefers system binaries on `PATH` and auto-installs missing servers via Mason without extra bridge plugins), native `vim.lsp.config()` and `vim.lsp.enable()` (do not use legacy `require("lspconfig").<server>.setup()`), native completion (`vim.lsp.completion.enable`), native inlay hints (`vim.lsp.inlay_hint.enable`), and Neovim built-in LSP keymaps (`grn`, `gra`, `grr`, `gri`, `grt`, `grx`, `gO`, `K`, `<C-]>`, `<C-s>`, `]d`/`[d`).

### Documentation & Language
- **English-only codebase**: Write all code, comments, configuration files, and commit messages in **English only** (`README.KO.md` is the sole exception).
- **`README.md` must be written in English.**
- **`README.KO.md` must be maintained separately in Korean** and kept in sync with `README.md`.
- Link between `README.md` and `README.KO.md` at the top of each file, and ensure both are listed in `.chezmoiignore`.

## Git & Security

- **Sync first**: The user often edits deployed files directly under `~/.config/nvim` (or `~/AppData/Local/nvim`) and pushes via `chezmoi re-add` + `chezmoi git`. Always `git fetch` / `git pull --rebase` before committing or pushing.
- **No secrets**: Never commit API keys, tokens, credentials, or machine-specific private paths. Use chezmoi templates (`.tmpl`) for OS- or host-specific differences.
- **Commit style**: Use concise Conventional Commits (e.g., `feat(nvim): ...`, `fix: ...`, `docs: ...`, `chore: ...`).
