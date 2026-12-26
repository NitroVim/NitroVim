local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim",
    lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { import = "nitro.plugins.ui" },
  { import = "nitro.plugins.themes" },
  { import = "nitro.plugins.editor" },
  { import = "nitro.plugins.lsp" },
  { import = "nitro.plugins.completion" },
  { import = "nitro.plugins.dap" },
  { import = "nitro.plugins.snippets" },
  { import = "nitro.plugins.treesitter" },
  { import = "nitro.plugins.languages" },
  { import = "nitro.plugins.dependencies" },
}, {
  performance = {
    cache = {
      enabled = true,
    },
    reset_packpath = true,
    rtp = {
      reset = true,
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
