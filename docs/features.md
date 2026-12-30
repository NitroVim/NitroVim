# Advanced Features

NitroVim includes deep integrations for modern development workflows.

## Debugging (DAP)

Using `nvim-dap` and `nvim-dap-ui`.
- Full-featured debugger within Neovim.
- Support for multiple languages via Mason.

## Dynamic UI

- **Transparent Mode**: Enabled via `transparent.nvim` for consistent aesthetics.
- **Dropbar Winbar**: IDE-style breadcrumb winbar with LSP/Treesitter context and dropdown navigation.
- **Noice**: Enhanced command line, message, and popup UI.
- **Notifications**: Styled notifications via `nvim-notify`.

## Specialized Editing

- **NitroLearn**: An interactive learning dashboard accessible via `:NitroLearn`. It helps you master both standard Vim motions and the specialized NitroVim keymaps.
- **Snippets**: Powered by `Luasnip` and `friendly-snippets`. Use `<C-k>` to expand and jump, and `<C-j>` to go back.
- **Text Case**: Batch convert strings between camelCase, snake_case, etc., with Telescope integration.
- **NuGet Gallery**: Manage .NET packages directly from the editor.
- **Render Markdown**: Premium rendering of Markdown files within the buffer.
- **Autosave**: Debounced silent auto-saving with warning notifications on write failures.

## Diagnostics

- **Native LSP UI**: Hover, definitions, references, code actions, and rename via Neovim's built-in LSP client.
- **Tiny Inline Diagnostic**: Elegant and non-intrusive inline diagnostic messages.
- **Trouble**: Toggle diagnostics, symbols, LSP references, location lists, and quickfix lists.
