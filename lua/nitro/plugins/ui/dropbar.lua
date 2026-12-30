return {
	"Bekaboo/dropbar.nvim",
	event = "VeryLazy",
	config = function()
		local dropbar_configs = require("dropbar.configs")
		local default_enable = dropbar_configs.opts.bar.enable

		require("dropbar").setup({
			bar = {
				enable = function(buf, win, info)
					if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype == "terminal" then
						return false
					end
					return default_enable(buf, win, info)
				end,
			},
		})
	end,
}
