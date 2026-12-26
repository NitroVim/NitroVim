return {
  "L3MON4D3/LuaSnip",
  event = "InsertEnter",
  dependencies = {
    "rafamadriz/friendly-snippets",
  },
  config = function()
    require("nitro.snippets.snippets")
    require("nitro.snippets.custom.custom_snippets")
  end,
}
