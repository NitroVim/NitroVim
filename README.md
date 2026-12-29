![Banner](https://github.com/user-attachments/assets/ac4a7952-4876-423f-a9bc-119891b62b42)

<h3 align="center">A modern, blazing-fast Neovim distribution designed for an exceptional development experience.</h3>

<p align="center">
  <a href="https://github.com/NitroVim/NitroVim/stargazers">
    <img src="https://img.shields.io/github/stars/NitroVim/NitroVim?style=for-the-badge&color=yellow" alt="Stars" />
  </a>
  <a href="https://github.com/NitroVim/NitroVim/network/members">
    <img src="https://img.shields.io/github/forks/NitroVim/NitroVim?style=for-the-badge&color=blue" alt="Forks" />
  </a>
  <a href="https://github.com/NitroVim/NitroVim/issues">
    <img src="https://img.shields.io/github/issues/NitroVim/NitroVim?style=for-the-badge&color=orange" alt="Issues" />
  </a>
  <a href="https://github.com/NitroVim/NitroVim/pulls">
    <img src="https://img.shields.io/github/issues-pr/NitroVim/NitroVim?style=for-the-badge&color=purple" alt="Pull Requests" />
  </a>
  <a href="https://github.com/NitroVim/NitroVim/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/NitroVim/NitroVim?style=for-the-badge&color=success" alt="License" />
  </a>
  <a href="https://github.com/NitroVim/NitroVim/releases/latest">
    <img src="https://img.shields.io/github/v/release/NitroVim/NitroVim?style=for-the-badge&color=brightgreen" alt="Latest Release" />
  </a>
  <a href="https://github.com/NitroVim/NitroVim">
    <img src="https://img.shields.io/github/repo-size/NitroVim/NitroVim?style=for-the-badge&color=red" alt="Repo Size" />
  </a>

</p>

## Problem & Solution

**Problem:**
There are many excellent Neovim distributions available, but most require extensive configuration to get a smooth, modern development experience. This setup process can be time-consuming and frustrating, especially for newcomers.

**Solution:**
**NitroVim** comes pre-configured with:

* Fast startup with lazy-loaded plugins
* Modern UI with 20+ themes and transparency support
* Built-in LSP, fuzzy finder, git integration, and more
* Smart defaults for keybindings and code navigation

With NitroVim, you get a **ready-to-use, blazing-fast Neovim setup** without spending hours configuring plugins and settings. Just install, and start coding.

## Table of Contents

- [Features](#-features)
- [Keybindings](#-keybindings)
- [Installation](#-installation)
- [Documentation](#-documentation)
- [Plugins](#-plugins)
- [Language Support](#-language-support)
- [Customization](#-customization)
- [Troubleshooting](#-troubleshooting)

## Features

- **LSP Integration** - Native language server support
- **Smart Completion** - Context-aware suggestions
- **Fuzzy Finding** - Quick file and text search
- **File Explorer** - Tree-style project navigation
- **20+ Themes** - With transparency support
- **Lazy Loading** - Fast startup times
- **Git Integration** - Built-in source control
- **Plugin System** - Extensible architecture
- **Transparent UI** - Adjustable window and panel opacity for seamless desktop blending

## Keybindings

### General

| Key          | Action               |
| ------------ | -------------------- |
| `<Space>`    | Leader key           |
| `<C-\>`      | Toggle terminal      |
| `<leader>lg` | Open Lazygit         |
| `<C-n>`      | Toggle file explorer |
| `<C-p>`      | Find files           |
| `<leader>ff` | Fuzzy finder         |

### LSP

| Key          | Action           |
| ------------ | ---------------- |
| `gd`         | Go to definition |
| `gr`         | Show references  |
| `K`          | Show hover       |
| `<leader>ca` | Code actions     |
| `<leader>rn` | Rename symbol    |

### Navigation

| Key           | Action          |
| ------------- | --------------- |
| `<C-h>`       | Window left     |
| `<C-j>`       | Window down     |
| `<C-k>`       | Window up       |
| `<C-l>`       | Window right    |
| `<leader>l`   | Next buffer     |
| `<leader>k`   | Previous buffer |

### Code

| Key         | Action              |
| ----------- | ------------------- |
| `gcc`       | Toggle comment      |
| `<leader>f` | Format document     |
| `]d`        | Next diagnostic     |
| `[d`        | Previous diagnostic |

## Theme & Appearance

| Command               | Description              |
| --------------------- | ------------------------ |
| `:TransparentEnable`  | Enable transparency      |
| `:TransparentDisable` | Disable transparency     |
| `:TransparentToggle`  | Toggle transparency      |
| `:ThemeSwitch`        | Open theme switcher menu |

## Documentation

Detailed documentation can be found in the [docs](./docs) directory:

- [Keymaps](./docs/keymaps.md) - Full list of shortcuts
- [Commands](./docs/commands.md) - Custom user commands
- [Plugins](./docs/plugins.md) - Plugin overview and configuration
- [Features](./docs/features.md) - AI Chat, Debugging, and more
- [Customization](./docs/customization.md) - How to extend NitroVim

## Learning & Documentation

| Command       | Description                      |
| ------------- | -------------------------------- |
| `:NitroLearn` | Open NitroVim learning dashboard |
| `:Dashboard`  | Open NitroVim start screen       |

## 🛠️ Installation

### Prerequisites

- [Neovim](https://github.com/neovim/neovim/blob/master/INSTALL.md) >= 0.12.0
- [Git](https://git-scm.com/downloads)
- [ripgrep](https://github.com/BurntSushi/ripgrep) (live grep)
- [fd](https://github.com/sharkdp/fd) (file finding)
- [Node.js](https://nodejs.org/en/download) >= 18 with npm (for LSP servers)
- A C compiler and [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) (for Treesitter parsers)
- `curl`, `unzip`, and `tar` (for plugin and tool installation)
- [A Nerd Font](https://www.nerdfonts.com/font-downloads)
- [Lazygit](https://github.com/jesseduffield/lazygit) (optional, for git integration)

Formatting is **manual**: press `<leader>f` to format the current buffer with LSP. NitroVim does not format on save or when leaving insert mode.

#### Installing Lazygit

**Windows (using winget)**:

```powershell
winget install jesseduffield.lazygit
```

**Windows (using Chocolatey)**:

```powershell
choco install lazygit
```

**Windows (using Scoop)**:

```powershell
scoop install lazygit
```

**macOS**:

```bash
brew install lazygit
```

**Linux (using snap)**:

```bash
snap install lazygit
```

**Linux (using pacman)**:

```bash
pacman -S lazygit
```

**Manual Installation**:
Download the latest release from [Lazygit Releases](https://github.com/jesseduffield/lazygit/releases)

### Windows (Powershell)

#### Install Neovim
```powershell
winget install Neovim.Neovim
```

#### OR with Chocolatey

```powershell
choco install neovim
```

#### Install NitroVim

Back up any existing Neovim configuration first; this command extracts into `$env:LOCALAPPDATA\nvim`.

```powershell
curl.exe -fsSL https://github.com/NitroVim/NitroVim/archive/refs/heads/main.zip -o "$env:TEMP\NitroVim.zip"
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\nvim" | Out-Null
tar.exe -xf "$env:TEMP\NitroVim.zip" -C "$env:LOCALAPPDATA\nvim" --strip-components=1
```

### Linux/macOS

```bash
curl -fsSL https://raw.githubusercontent.com/NitroVim/NitroVim/main/install.sh | bash
```

This downloads the latest NitroVim archive, checks core dependencies and Neovim 0.12+, and installs into `~/.config/nvim`. It stops if that directory already exists rather than overwriting your configuration.

To inspect the script before running it:

```bash
curl -fsSL https://raw.githubusercontent.com/NitroVim/NitroVim/main/install.sh -o install.sh
less install.sh
bash install.sh
```

## Plugins

Core plugins included:

- nvim-tree (File explorer)
- telescope.nvim (Fuzzy finder)
- mason.nvim (LSP installer)
- nvim-cmp (Completion)
- treesitter (Syntax)
- toggleterm (Terminal)
- gitsigns (Git integration)
- bufferline (Tab management)
- lualine (Status line)
- noice.nvim (UI improvements)
- project.nvim (Project management)
- auto-session (Session management)

## Language Support

Built-in support for:

- JavaScript/TypeScript
- Python
- C#/.NET
- C/C++
- Rust
- HTML/CSS
- React/Next.js
- Lua
- Markdown
- JSON/YAML
- And more...

## Customization

For detailed instructions on personalizing NitroVim, see the [Customization Guide](./docs/customization.md).

### Adding Plugins

Plugins are split by category under `lua/nitro/plugins/` (for example `ui/`, `editor/`, `lsp/`, `languages/`), with one plugin per file. Add a new file to the matching folder:

```lua
-- lua/nitro/plugins/editor/which-key.lua
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {},
}
```

New files are auto-imported by `lua/nitro/plugins/init.lua`.

### Changing Settings

Edit `lua/nitro/core/options.lua`:

```lua
vim.opt.option_name = value
```

### Custom Keymaps

Edit `lua/nitro/core/keymaps.lua`:

```lua
vim.keymap.set('mode', 'key', 'action')
```

## Screenshots

#### Dashboard
<img width="1896" height="1023" alt="image" src="https://github.com/user-attachments/assets/e3ae58b0-d83a-4d55-b1ee-bbf6bea4f46f" />

#### Editor
<img width="1896" height="1023" alt="image" src="https://github.com/user-attachments/assets/1fff5f73-6eaf-435b-8daa-824ab6a76450" />

#### Fuzzy Finder
<img width="1896" height="1023" alt="image" src="https://github.com/user-attachments/assets/a50b22f4-da3c-4592-8b2c-5032f9904e70" />

#### LazyGit
<img width="1896" height="1023" alt="image" src="https://github.com/user-attachments/assets/a62292d7-20ba-4002-ad4b-19f33274a523" />

#### 20+ Themes
<img width="1896" height="1023" alt="image" src="https://github.com/user-attachments/assets/cf3312b0-04dd-4d87-9dd4-d74825808a26" />

#### Transparency
<img width="1896" height="1023" alt="image" src="https://github.com/user-attachments/assets/e709e45d-7e64-42f0-a8ee-2446e56b3277" />

## Troubleshooting

1. Run health checks:

```vim
:checkhealth
```

2. Update plugins:

```vim
:Lazy update
```

3. Common issues:

   - Icons not showing? Install a Nerd Font
   - LSP not working? Run `:Mason` to install servers
   - Slow startup? Check `:Lazy profile`

4. Reporting Issues:
   If you encounter any problems:
   1. Check the [existing issues](https://github.com/NitroVim/NitroVim/issues) first
   2. [Open a new issue](https://github.com/NitroVim/NitroVim/issues/new) with:
      - NitroVim version (`git rev-parse HEAD` in your config directory)
      - Neovim version (`:version`)
      - Operating system
      - Steps to reproduce
      - Expected vs actual behavior
      - Screenshots/error messages if applicable
      - Relevant config files or changes you made

## Performance

- Startup Time: ~60ms (tested with Neovim 0.12.6 and 0.13.0)
- Memory Usage: ~100MB
- Lazy-loaded plugins: 80%
