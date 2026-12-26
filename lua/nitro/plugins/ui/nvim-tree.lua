return {
  "nvim-tree/nvim-tree.lua",
  cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus", "NvimTreeFindFile", "NvimTreeRefresh", "FileExplorer" },
  keys = {
    { "<leader>e", "<cmd>NvimTreeToggle<CR>",   desc = "Toggle File Explorer" },
    { "<leader>h", "<cmd>NvimTreeFocus<CR>",    desc = "Focus File Explorer" },
    { "<leader>r", "<cmd>NvimTreeRefresh<CR>",  desc = "Refresh File Explorer" },
    { "<leader>n", "<cmd>NvimTreeFindFile<CR>", desc = "Find File in Explorer" },
    { "<leader>o", "<cmd>NvimTreeFocus<CR>",    desc = "Focus File Explorer" },
  },
  dependencies = { "nvim-tree/nvim-web-devicons" },
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function(data)
        if vim.fn.isdirectory(data.file) == 1 then
          require("nitro.ui.nvimtree")
        end
      end,
    })
  end,
  config = function()
    require("nitro.ui.nvimtree")
  end,
}
