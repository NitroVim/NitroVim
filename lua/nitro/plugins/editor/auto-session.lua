return {
  "rmagatti/auto-session",
  cmd = { "SessionSave", "SessionRestore", "SessionDelete" },
  config = function()
    vim.o.sessionoptions = "buffers,curdir,tabpages,winsize,help,globals,skiprtp,folds,localoptions"

    require("auto-session").setup({
      log_level = "info",
      auto_session_enabled = true,
      auto_save_enabled = true,
      auto_restore_enabled = false,
      auto_session_suppress_dirs = { "~/" },
    })
  end,
}
