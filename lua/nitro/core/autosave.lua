local timer = vim.uv.new_timer()
timer:unref()

local pending = {}

local function is_saveable(buf)
	return vim.api.nvim_buf_is_valid(buf)
		and vim.api.nvim_buf_is_loaded(buf)
		and vim.bo[buf].modified
		and vim.bo[buf].modifiable
		and not vim.bo[buf].readonly
		and vim.bo[buf].buftype == ""
		and vim.bo[buf].filetype ~= ""
		and vim.api.nvim_buf_get_name(buf) ~= ""
end

local function save_pending()
	local buffers = {}
	for buf in pairs(pending) do
		buffers[#buffers + 1] = buf
	end
	pending = {}

	for _, buf in ipairs(buffers) do
		if is_saveable(buf) then
			local name = vim.api.nvim_buf_get_name(buf)
			local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
				vim.cmd("silent write")
			end)
			if not ok then
				vim.notify(("AutoSave: failed to save %s: %s"):format(name, err), vim.log.levels.WARN)
			end
		end
	end
end

local function schedule_save(args)
	local buf = args.buf
	if not buf or buf == 0 then
		buf = vim.api.nvim_get_current_buf()
	end

	pending[buf] = true

	timer:stop()
	timer:start(500, 0, function()
		vim.schedule(save_pending)
	end)
end

vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost" }, {
	pattern = "*",
	callback = schedule_save,
})
