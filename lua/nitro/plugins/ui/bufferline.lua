return {
	"akinsho/bufferline.nvim",
	version = "*",
	event = "VeryLazy",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	init = function()
		if vim.nonnil and vim.F and vim.F.if_nil then
			vim.F.if_nil = vim.nonnil
		end
	end,
	config = function()
		require("nitro.ui.tabs")
	end,
}
