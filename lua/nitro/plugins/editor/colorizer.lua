return {
  "catgoose/nvim-colorizer.lua",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    options = {},
    filetypes = {
      "*",
      "!NvimTree",
      "!dashboard",
      "!alpha",
      "!lazy",
      "!TelescopePrompt",
      "!neo-tree",
    },
  },
}
