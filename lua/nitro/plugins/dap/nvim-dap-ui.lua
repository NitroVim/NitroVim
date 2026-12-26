local dap_config = require("nitro.core.dap")

return {
  "rcarriga/nvim-dap-ui",
  lazy = true,
  dependencies = {
    "mfussenegger/nvim-dap",
    "nvim-neotest/nvim-nio",
  },
  config = dap_config.setup_dapui,
}
