return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Telescope find files" },
    { "<leader>fg", "<cmd>Telescope live_grep<CR>",  desc = "Telescope live grep" },
    { "<leader>fb", "<cmd>Telescope buffers<CR>",    desc = "Telescope buffers" },
    { "<leader>fh", "<cmd>Telescope help_tags<CR>",  desc = "Telescope help tags" },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "ahmedkhalf/project.nvim",
  },
  config = function()
    require("nitro.core.telescope")
  end,
}
