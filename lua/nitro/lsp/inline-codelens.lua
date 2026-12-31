-- Neovim 0.12 reimplemented CodeLens and changed its rendering from inline
-- (end-of-line virtual text) to virtual lines above the code. Restore the
-- 0.11-style inline rendering by overriding the built-in provider's renderer.
if vim.fn.has("nvim-0.12") ~= 1 then
	return
end

require("vim.lsp.codelens")

local api = vim.api
local util = require("vim.lsp.util")
local Capability = require("vim.lsp._capability")
local Provider = Capability.all and Capability.all.codelens

if not Provider or Provider._inline_codelens_patched then
	return
end

Provider._inline_codelens_patched = true

local function set_inline_lens(bufnr, namespace, row, chunks)
	api.nvim_buf_clear_namespace(bufnr, namespace, row, row + 1)
	api.nvim_buf_set_extmark(bufnr, namespace, row, 0, {
		virt_text = chunks,
		virt_text_pos = "eol",
		hl_mode = "combine",
	})
end

local function build_chunks(lenses, client, provider)
	local chunks = {}
	local has_unresolved = false

	for _, lens in ipairs(lenses) do
		if not lens.command then
			has_unresolved = true
			if client then
				provider:resolve(client, lens)
			end
		elseif lens.command.title then
			if #chunks > 0 then
				table.insert(chunks, { " | ", "LspCodeLensSeparator" })
			end
			table.insert(chunks, { lens.command.title, "LspCodeLens" })
		end
	end

	return chunks, has_unresolved
end

function Provider:on_win(toprow, botrow)
	local bufnr = self.bufnr

	-- Neovim 0.12.x layout (state.row_lenses[row] = lsp.CodeLens[]).
	if self.row_version then
		for row = toprow, botrow do
			if self.row_version[row] ~= self.version then
				for client_id, state in pairs(self.client_state) do
					local namespace = state.namespace
					local lenses = state.row_lenses[row]

					if lenses and #lenses > 0 then
						table.sort(lenses, function(a, b)
							return a.range.start.character < b.range.start.character
						end)
						local client = vim.lsp.get_client_by_id(client_id)
						local chunks = build_chunks(lenses, client, self)
						if #chunks == 0 then
							chunks = { { "", "LspCodeLens" } }
						end
						set_inline_lens(bufnr, namespace, row, chunks)
					else
						api.nvim_buf_clear_namespace(bufnr, namespace, row, row + 1)
					end

					self.row_version[row] = self.version
				end
			end
		end

		if botrow == api.nvim_buf_line_count(bufnr) - 1 then
			for _, state in pairs(self.client_state) do
				api.nvim_buf_clear_namespace(bufnr, state.namespace, botrow + 1, -1)
			end
		end
		return
	end

	-- Neovim 0.13+ layout (state.row_lenses[row] = { lenses, version }).
	for row = toprow, botrow do
		for client_id, state in pairs(self.client_state) do
			if state.version == util.buf_versions[bufnr] then
				local row_lenses = state.row_lenses[row]
				if not row_lenses then
					api.nvim_buf_clear_namespace(bufnr, state.namespace, row, row + 1)
				elseif row_lenses.version ~= state.version then
					row_lenses.version = state.version
					table.sort(row_lenses.lenses, function(a, b)
						return a.range.start.character < b.range.start.character
					end)
					local client = vim.lsp.get_client_by_id(client_id)
					local chunks, has_unresolved = build_chunks(row_lenses.lenses, client, self)
					local had_extmark = #api.nvim_buf_get_extmarks(bufnr, state.namespace, { row, 0 }, { row, -1 }, {}) > 0

					if not has_unresolved or not had_extmark then
						if #chunks == 0 then
							chunks = { { "", "LspCodeLens" } }
						end
						set_inline_lens(bufnr, state.namespace, row, chunks)
					end
				end
			end
		end
	end

	if botrow == api.nvim_buf_line_count(bufnr) - 1 then
		for _, state in pairs(self.client_state) do
			api.nvim_buf_clear_namespace(bufnr, state.namespace, botrow + 1, -1)
		end
	end
end
