# Dotfiles

Personal cross-platform dotfiles for Windows, Linux/WSL, and macOS.

If you are onboarding to this setup, start here:
- `CHEATSHEET.md` (daily commands + workflow)

## Table of contents

- [What this repo includes](#what-this-repo-includes)
- [Quick start](#quick-start)
- [Platform installs](#platform-installs)
- [AI coding CLIs and skills](#ai-coding-clis-and-skills)
- [Shell setup](#shell-setup)
- [Neovim and editor workflow](#neovim-and-editor-workflow)
- [Python environments (uv first, conda legacy)](#python-environments-uv-first-conda-legacy)
- [Optional webdev stack](#optional-webdev-stack)
- [Tooling and command profile](#tooling-and-command-profile)
- [Windows extras](#windows-extras)
- [Troubleshooting](#troubleshooting)

## What this repo includes

- Shell configs:
  - Zsh: `.zshrc`, `.zshenv`, `.zsh/`
  - Bash: `.bashrc`
  - PowerShell: `.windows/powershell/profile.ps1`
- Prompt config: `.config/starship.toml`
- Package baseline for macOS: `Brewfile`, `setup.sh`
- AI assistant config/skills: `.claude/skills/`
- Optional Windows app/config customizations in `.windows/`

Core CLI stack used by these configs:
- `starship`
- `zoxide`
- `fzf`
- `ag` (The Silver Searcher)
- `bat`
- `eza` / `exa`
- `neovim`
- `uv` (primary Python package/project workflow)
- `ruff` (installed via `uv tool`)

Conda remains supported for legacy environments.

## Quick start

1) Clone this repo

```bash
git clone https://github.com/JDLanctot/dotfiles.git ~/dotfiles
```

2) Install platform tools from [Platform installs](#platform-installs)

3) Link/copy the shell files you want from this repo into your home directory

4) Restart your terminal and verify:

```bash
zoxide --version
fzf --version
ag --version
bat --version
nvim --version
uv --version
ruff --version
```

5) Open `CHEATSHEET.md` and test the daily workflows (`..`, `fzn`, `ca`, `caz`, `z <query>`)

## Platform installs

### Windows (PowerShell)

Install dependencies with Chocolatey:

```powershell
choco install starship zoxide fzf ag bat
Install-Module -Name PSFzf
```

Install `uv` (official installer):

```powershell
irm https://astral.sh/uv/install.ps1 | iex
uv tool install ruff
```

If script execution blocks your profile:

```powershell
Set-ExecutionPolicy RemoteSigned
```

### Linux / WSL (apt)

```bash
sudo apt update
sudo apt install zsh fzf zoxide bat silversearcher-ag eza neovim
```

Install `uv` (official installer):

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
uv tool install ruff
```

Optional but expected by current zsh setup:

```bash
sudo apt install zsh-autosuggestions
```

### macOS (Homebrew)

The repo includes a Brew bootstrap script and package manifest:

```bash
./setup.sh
```

This installs Homebrew (if needed) and applies `Brewfile`.

`uv` is included in this repo's `Brewfile`.
Ruff install:

```bash
uv tool install ruff
```

## AI coding CLIs and skills

This repo supports both Claude CLI and OpenCode. Install at least one, then sync local skills.

### Install Claude CLI

Official installers:

- macOS / Linux / WSL:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

- Windows PowerShell:

```powershell
irm https://claude.ai/install.ps1 | iex
```

Alternative package manager options are available in official docs.

### Install OpenCode

Official installers:

- Cross-platform install script:

```bash
curl -fsSL https://opencode.ai/install | bash
```

- Node-based install:

```bash
npm install -g opencode-ai
```

- Windows alternatives include `choco install opencode`.

### Verify install

```bash
claude --version
opencode --version
```

### Install shared skills into `~/.claude`

If this repo includes `.claude/skills`, copy or symlink it into your user-level Claude directory.

Linux/macOS:

```bash
mkdir -p ~/.claude
ln -sfn ~/dotfiles/.claude/skills ~/.claude/skills
```

PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.claude" | Out-Null
New-Item -ItemType SymbolicLink -Force -Path "$HOME\.claude\skills" -Target "$HOME\dotfiles\.claude\skills"
```

After linking, restart Claude/OpenCode so the skills are picked up.

## Shell setup

Use the shell profile for your platform:

- Zsh: `.zshrc` + `.zshenv` + `.zsh/`
- Bash: `.bashrc`
- PowerShell: `.windows/powershell/profile.ps1`

Recommended approach: symlink from your home directory to files in this repo.

### Linux/WSL symlink example

```bash
ln -sfn ~/dotfiles/.zshrc ~/.zshrc
ln -sfn ~/dotfiles/.zshenv ~/.zshenv
ln -sfn ~/dotfiles/.zsh ~/.zsh
ln -sfn ~/dotfiles/.bashrc ~/.bashrc
ln -sfn ~/dotfiles/.config/starship.toml ~/.config/starship.toml
```

### PowerShell 7 on Windows

PowerShell resolves redirected Documents folders through `$PROFILE`. From the repo root,
use these commands on a fresh installation. Merge existing profiles first, especially
any Conda initialization block that runs the Python hook and activates base.

```powershell
New-Item -ItemType Directory -Force (Split-Path $PROFILE) | Out-Null
uv python install 3.12
uv venv --managed-python --python 3.12 --seed "$env:LOCALAPPDATA\uv\shell"
Copy-Item .windows/powershell/all-hosts.ps1 $PROFILE.CurrentUserAllHosts
Copy-Item .windows/powershell/profile.ps1 $PROFILE.CurrentUserCurrentHost
```

The all-hosts file puts the seeded Python on PATH for new shells unless a venv or
Conda environment is inherited. It loads the local Miniconda PowerShell hook if
installed under `C:\tools\miniconda3`. The Windows installer copies the console profile and loads the all-hosts
settings through a managed include. It keeps unrelated all-hosts customizations
and makes backups before changing an existing profile.

Open a new tab after changing either file. Run `./.windows/powershell/Measure-Startup.ps1`
in the same directory before and after tuning. It measures a fresh process, one prompt
and exit, including Git status in a repository. Use `topcpu 5` for a five-second
sample of process CPU as a percentage of total capacity.

Reload profiles:

- Bash: `source ~/.bashrc`
- Zsh: `source ~/.zshrc`
- PowerShell: `. $PROFILE`

## Neovim and editor workflow

See the [Neovim key guide](.config/nvim/KEYBINDS.md) for reviewing agent edits,
resolving conflicts, navigating with Harpoon 2, and managing tabs and splits.
Use Space gd to review a working tree, Space pv for netrw and Ctrl+G to toggle
the file panel. Opening a directory uses netrw. Space h opens the dashboard.

- Open a project: `nvim .`
- Fuzzy open into Neovim: `fzn`
- In PowerShell, fuzzy open into VS Code: `fzc`

Neovim is installed as part of the managed package set (`Brewfile` on macOS, apt/choco on Linux/Windows).

## Python environments (uv first, conda legacy)

Default approach for new work: use `uv` + `pyproject.toml`.

Recommended modern Python protocol:
- Project metadata and dependencies in `pyproject.toml` (PEP 621 style).
- Locked, reproducible envs with `uv.lock`.
- Run tools and scripts through `uv run ...`.

Typical new-project flow:

```bash
uv init my_project --python 3.12
cd my_project
uv add ruff pytest
uv sync
uv run pytest
```

Typical existing-project flow:

```bash
uv sync
uv run python -m your_package
```

Lint/format workflow with Ruff:

```bash
uv run ruff check .
uv run ruff format .
```

### PowerShell, Bash and Zsh environment shortcuts

| Command | Effect |
| --- | --- |
| `ca` or `ua` | Create or activate the current directory’s `.venv` |
| `caz labtrack` or `uaz labtrack` | Jump by path or zoxide query, then run `ca` |
| `ca research` | Create or reuse a named uv environment in `%LOCALAPPDATA%\uv\envs` or `~/.local/share/uv/envs` |
| `ca .\research` | Use an explicit local environment path |
| `uvenvs` | List named uv environments |
| `deactivate` | Leave the active venv |
| `conda activate markets` | Use an existing legacy Conda environment |

New environments start empty. Use `uv sync` for project dependencies, or
`uv pip install` for packages in an activated named environment. In a venv
without pip, the PowerShell `pip` function forwards to `uv pip`. Use `uv run`
for project commands. A uv environment and a Conda environment with the same
name are independent. Leave one before activating the other.

### Workstation defaults

Use `balanced uv run pytest -n auto` or `balanced pnpm exec vitest run` to give
supported worker pools up to half the logical CPUs for one command. Existing
lower limits are respected. This is a hint to individual tools. Programs that
ignore these variables need their own flags, such as `jest --maxWorkers=50%`.
The parent shell and running jobs keep their settings.

The three setup repos include `.gitconfig-performance` only for repositories
under `~/Research/`. It enables the untracked cache, preloading, index v4 for
new indexes, and commit graphs on fetch. Use `git config --local core.untrackedCache false`
on filesystems where `git update-index --test-untracked-cache` fails.

On Windows, `.windows/powershell/New-ResearchEnv.ps1 -Name markets` provisions a
named environment from a recipe. Run it before using `ca markets` on a new PC.
The other recipes are `rewrite-ai-authorship`, `headroom` and `netrl`. Headroom
defaults to 0.27.0. Pass `-HeadroomWheel` for a local 0.26.0 wheel. NetRL needs
an existing checkout (override with `-NetrlPath`) and uses Windows x64 CUDA 12.4
wheels. It links the checkout for imports and does not install system drivers.
These recipes cover Python dependencies. They do not reproduce native Conda
toolchains or lock every transitive version.

## Optional webdev stack

Use this if you want frontend/infrastructure tooling beyond the base shell setup.

Includes:
- `biome` (JS/TS formatter + linter)
- `aws` CLI
- `sst`

Prereq:
- Node.js (recommend Node 20+; `nvm` is already wired in shell configs)

### Windows (PowerShell)

```powershell
choco install awscli
npm install -g @biomejs/biome sst
```

### Linux / WSL

```bash
sudo apt install awscli
npm install -g @biomejs/biome sst
```

### macOS

```bash
brew install awscli
npm install -g @biomejs/biome sst
```

Verify:

```bash
biome --version
aws --version
sst version
```

## Tooling and command profile

The setup is tuned for fast navigation and fuzzy workflows:

- Directory movement:
  - `..`, `...`, `....`
- Smart jump:
  - `z <query>` (`zoxide`)
- Fuzzy picking:
  - `fzf` + `bat` preview
  - default file source uses `ag` via `FZF_DEFAULT_COMMAND`
- PowerShell uv helpers include `ca`, `caz`, `uvenvs` and `deactivate`.
- uv/Ruff helpers:
  - `uvs` sync dependencies
  - `uvr` run any command via `uv run`
  - `uvt` run pytest via `uv run pytest`
  - `rufffix` run Ruff autofix + format

For full day-to-day command reference, use `CHEATSHEET.md`.

## Windows extras

The `.windows/` directory contains optional app-specific configs and tweaks for tools such as:

- Windows Terminal
- Firefox
- Obsidian
- Steam
- Discord
- Zebar/GlazeWM
- Registry tweak snippets under `.windows/_reg/`

Use Windows Startup apps for per-user launch choices. The PowerShell scripts
`Set-ManualDiscord.ps1` and `Repair-SignIn.ps1` support `-WhatIf`. The latter
requires elevation and only reverses the exact obsolete Rainmeter and Flow
Launcher Winlogon entry. Both save original values under
`%LOCALAPPDATA%\Dotfiles\Backups`.

## Troubleshooting

- `fzf` opens but list is empty:
  - confirm `ag` is installed and on `PATH`
- preview pane in fuzzy finder is broken:
  - confirm `bat` is installed and on `PATH`
- profile updates not loading:
  - source profile manually (see Shell setup)
- WSL + VS Code interop issues:
  - check `.zsh/wsl2fix.zsh`

## License

MIT. See `LICENSE`.
