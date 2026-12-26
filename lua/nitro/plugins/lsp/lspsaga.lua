return {
  "nvimdev/lspsaga.nvim",
  event = "LspAttach",
  cmd = "Lspsaga",
  config = function()
    require("lspsaga").setup({
      ui = {
        winbar = {
          enabled = false,
        },
      },
      lightbulb = {
        enable = false,
      },
    })
    vim.lsp.handlers["textDocument/hover"] =
        require("lspsaga.hover").hover_handler
  end,
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
}
