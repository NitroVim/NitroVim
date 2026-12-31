# Customization & Extension Guide

NitroVim is designed to be highly modular and customizable. This guide provides detailed instructions on how to tailor the distribution to your specific needs.

## 1. Changing Editor Options

Core Neovim options (tab width, line numbers, performance settings) are managed in `lua/nitro/core/options.lua`.

**Example: Switch to Relative Line Numbers**

```lua
vim.opt.relativenumber = true
```

## 2. Appearance & Themes

NitroVim includes 20+ premium themes. You can switch them interactively with `:ThemeSwitch`.

### Persistent Theme Configuration

To change the default theme permanently, modify `lua/nitro/ui/colorschemes.lua` or use the `:ThemeSwitch` command, which saves your choice to `theme.json`.

### Transparency

You can toggle transparency with `:TransparentToggle`. Detailed group settings are in `lua/nitro/ui/transparent.lua`.

## 3. Customizing the UI

### Dashboard (Start Screen)

Modify `lua/nitro/ui/dashboard.lua` to change:

- **Header**: The ASCII art shown at the top.
- **Quotes**: The random tips shown at the bottom.
- **Center Actions**: The shortcut buttons (New File, Recent Files, etc.).

### Statusline (Lualine)

Configuration is in `lua/nitro/ui/statusline.lua`. You can:

- Change the **Mode Icon** (`󱐋`).
- Add/remove sections like `branch`, `diagnostics`, or the `clock`.

### Bufferline (Tabs)

Configuration is in `lua/nitro/ui/tabs.lua`.

- **Separator Style**: Change to `slant`, `padded`, or `block`.
- **Offsets**: Configure how the tabline behaves with sidebars like NvimTree.

## 4. Keymaps & Shortcuts

Global shortcuts are in `lua/nitro/core/keymaps.lua`.

**Example: Custom Mapping with Description**

```lua
map("n", "<leader>w", ":w<CR>", { desc = "Save File" })
```

## 5. Adding & Configuring Plugins

Plugins are grouped by category under `lua/nitro/plugins/`:

- `ui/` — bufferline, lualine, dropbar, dashboard, nvim-tree, transparent, noice, notify
- `themes/` — colorschemes
- `editor/` — telescope, toggleterm, gitsigns, etc.
- `lsp/` — lspconfig, mason, diagnostics, etc.
- `completion/`, `dap/`, `snippets/`, `treesitter/`, `languages/`, `dependencies/`

Each plugin lives in its own file. Add a new file to the appropriate folder and return a lazy.nvim spec:

```lua
-- lua/nitro/plugins/ui/which-key.lua
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = { ... },
}
```

Files are imported automatically by `lua/nitro/plugins/init.lua`.

### Customizing Autocompletion (Cmp)

Icons and behavior for the completion menu are in `lua/nitro/core/cmp.lua`. You can change the `kind_icons` table to use your preferred symbols.

## 6. Language Support (LSP)

NitroVim uses Mason for easy management.

1.  **Install**: Use `:Mason` to install new servers.
2.  **Enable**: Add the server name to the `vim.lsp.enable({...})` list in `lua/nitro/lsp/lsp.lua`.
3.  **Formatting**: Formatting is manual only. Press `<leader>f` to run `vim.lsp.buf.format` on the current buffer; there is no format-on-save or format-on-leave autocmd.

Pyright automatically uses the active `VIRTUAL_ENV`, or a project `.venv`, `venv`, or `env` directory when one is present. You can also set the interpreter for the current Python buffer with `:LspPyrightSetPythonPath /path/to/python`.

## 7. Snippets & Templates

NitroVim uses `Luasnip`. You can find the main snippet logic in `lua/nitro/snippets/snippets.lua`. Custom snippets can be added to the `lua/nitro/snippets/custom/` directory.

## 8. Auto-Save

Auto-save is implemented in `lua/nitro/core/autosave.lua` and loaded from `init.lua`.

- Saves modified normal buffers 500 ms after `InsertLeave`, `TextChanged`, or `FocusLost`.
- Successful saves are silent; write failures show a warning.
- Skips unnamed buffers, non-file buffers, unmodifiable/read-only buffers, and buffers without a filetype.
- To change the debounce delay, adjust `timer:start(500, ...)` in `lua/nitro/core/autosave.lua`.

> Auto-saving is separate from formatting: saving a buffer never triggers `<leader>f`.

## 9. Plugin Layout Reference

Plugins are loaded by `lua/nitro/plugins/init.lua` using lazy.nvim imports. Each category is a directory:

| Directory | Contents |
| --- | --- |
| `ui/` | bufferline, cliptree, dropbar, lualine, dashboard, nvim-tree, transparent, noice, notify |
| `themes/` | onedark, tokyonight, catppuccin, gruvbox, dracula, nord, everforest, monokai, rose-pine |
| `editor/` | telescope, toggleterm, gitsigns, colorizer, todo-comments, autopairs, surround, ts-autotag, trouble, project, auto-session, text-case |
| `lsp/` | nvim-lspconfig, mason, mason-lspconfig, tiny-inline-diagnostic |
| `completion/` | nvim-cmp and its sources |
| `dap/` | nvim-dap, nvim-dap-ui, nvim-nio |
| `snippets/` | LuaSnip, friendly-snippets, vim-vsnip |
| `treesitter/` | nvim-treesitter |
| `languages/` | easy-dotnet, mdx, render-markdown, vim-razor |
| `dependencies/` | plenary, web-devicons, nui, snacks |

To add a plugin, create a new `.lua` file in the appropriate directory and return a lazy.nvim spec. To remove a plugin, delete its file and remove its entry from `lazy-lock.json` if it is no longer needed.
