## Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## Testing

NitroVim smoke tests are run by GitHub Actions in `.github/workflows/ci.yml` on every push to `main` and pull request.

Run them locally with:

```bash
nvim --headless -c "luafile tests/smoke.lua"
```

The tests validate:

- All plugin spec files under `lua/nitro/plugins/` return valid specs and are imported by lazy.nvim.
- `:checkhealth vim.deprecated` reports no deprecated function usage.
- `VeryLazy` loads lualine, bufferline, notify, nvim-surround, noice, and transparency correctly.
- `.lua`, `.md`, and `.mdx` files open with the expected filetype and plugin setup.
- Neovim 0.12+ is enforced.

The workflow runs against Neovim `v0.12.6` and `v0.13.0`. It also enforces Lua formatting with StyLua.

Check formatting locally with:

```bash
stylua --check .
```
