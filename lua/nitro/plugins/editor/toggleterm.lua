return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec", "ToggleTermToggleAll" },
  keys = {
    {
      "<leader>lg",
      function()
        _LAZYGIT_TOGGLE()
      end,
      desc = "Toggle LazyGit",
    },
  },
  config = function()
    local ok, toggleterm = pcall(require, "toggleterm")
    if not ok then
      vim.notify("ToggleTerm not found!", vim.log.levels.WARN)
      return
    end

    toggleterm.setup({
      size = 20,
      open_mapping = [[<c-\>]],
      hide_numbers = true,
      shade_terminals = false,
      shading_factor = 2,
      start_in_insert = true,
      insert_mappings = true,
      persist_size = true,
      direction = "float",
      close_on_exit = true,
      shell = vim.o.shell,
      float_opts = {
        border = "curved",
        width = math.floor(vim.o.columns * 0.9),
        height = math.floor(vim.o.lines * 0.9),
        winblend = 5,
      },
    })

    local Terminal = require("toggleterm.terminal").Terminal

    local lazygit = Terminal:new({
      cmd = "lazygit",
      hidden = true,
      direction = "float",
      float_opts = {
        border = "curved",
        width = math.floor(vim.o.columns * 0.9),
        height = math.floor(vim.o.lines * 0.9),
      },
      on_open = function(term)
        vim.cmd("startinsert!")

        vim.keymap.set("n", "q", "<cmd>close<CR>", {
          buffer = term.bufnr,
          silent = true,
          desc = "Close LazyGit",
        })
      end,
      on_close = function()
        vim.cmd("startinsert!")
      end,
    })

    _LAZYGIT_TOGGLE = function()
      lazygit:toggle()
    end
  end,
}
