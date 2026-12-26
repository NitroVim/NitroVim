local timer = vim.uv.new_timer()
timer:unref()

local function schedule_save()
  timer:stop()
  timer:start(500, 0, function()
    vim.schedule(function()
      if vim.bo.modified and vim.bo.filetype ~= "" and vim.bo.buftype == "" then
        vim.cmd("silent! write")
      end
    end)
  end)
end

vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost" }, {
  pattern = "*",
  callback = schedule_save,
})
