local dap_config = require("nitro.core.dap")

return {
  "mfussenegger/nvim-dap",
  lazy = true,
  config = dap_config.setup_dap,
  keys = dap_config.keys,
}
