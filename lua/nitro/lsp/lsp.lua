require("nitro.core.diagnostics")
require("nitro.lsp.mason")
require("nitro.lsp.inline-codelens")

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local bufnr = args.buf
		local opts = { noremap = true, silent = true, buffer = bufnr }

		vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
		vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
		vim.keymap.set("n", "F", vim.lsp.buf.code_action, opts)
		vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
		vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
		vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
		vim.keymap.set("n", "[d", function()
			vim.diagnostic.jump({ count = -1, float = true })
		end, opts)
		vim.keymap.set("n", "]d", function()
			vim.diagnostic.jump({ count = 1, float = true })
		end, opts)
	end,
})

local capabilities = vim.lsp.protocol.make_client_capabilities()
local cmp_ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_ok then
	capabilities = cmp_lsp.default_capabilities(capabilities)
end

vim.lsp.config("*", {
	capabilities = capabilities,
})

local function is_dir(path)
	local stat = vim.uv.fs_stat(path)
	return stat ~= nil and stat.type == "directory"
end

local function is_file(path)
	local stat = vim.uv.fs_stat(path)
	return stat ~= nil and stat.type ~= "directory"
end

local function find_venv(root)
	if
		vim.env.VIRTUAL_ENV
		and is_dir(vim.env.VIRTUAL_ENV)
		and is_file(vim.fs.joinpath(vim.env.VIRTUAL_ENV, "pyvenv.cfg"))
	then
		return vim.env.VIRTUAL_ENV
	end
	if not root then
		return nil
	end
	for _, name in ipairs({ ".venv", "venv", "env" }) do
		local path = vim.fs.joinpath(root, name)
		if is_dir(path) and is_file(vim.fs.joinpath(path, "pyvenv.cfg")) then
			return path
		end
	end
end

local function venv_python(venv)
	local candidates = vim.fn.has("win32") == 1 and { { "Scripts", "python.exe" } }
		or {
			{ "bin", "python" },
			{ "bin", "python3" },
		}
	for _, parts in ipairs(candidates) do
		local path = venv
		for _, part in ipairs(parts) do
			path = vim.fs.joinpath(path, part)
		end
		if is_file(path) then
			return path
		end
	end
end

local function venv_site_packages(venv)
	local paths = {}
	local windows = vim.fs.joinpath(venv, "Lib", "site-packages")
	if is_dir(windows) then
		table.insert(paths, windows)
	end

	for _, lib_name in ipairs({ "lib", "lib64" }) do
		local lib_dir = vim.fs.joinpath(venv, lib_name)
		if is_dir(lib_dir) then
			for name, kind in vim.fs.dir(lib_dir) do
				if kind == "directory" and vim.startswith(name, "python") then
					local site_packages = vim.fs.joinpath(lib_dir, name, "site-packages")
					if is_dir(site_packages) then
						table.insert(paths, site_packages)
					end
				end
			end
		end
	end

	return paths
end

vim.lsp.config("pyright", {
	before_init = function(params, config)
		local root = params.rootPath
		if not root and params.rootUri and params.rootUri ~= "" then
			root = vim.uri_to_fname(params.rootUri)
		end
		if not root and params.workspaceFolders and params.workspaceFolders[1] then
			root = vim.uri_to_fname(params.workspaceFolders[1].uri)
		end

		local venv = find_venv(root)
		if not venv then
			return
		end

		local python_settings = {}
		local python = venv_python(venv)
		if python then
			python_settings.pythonPath = python
		end

		local site_packages = venv_site_packages(venv)
		if #site_packages > 0 then
			python_settings.analysis = { extraPaths = site_packages }
		end
		if vim.tbl_isempty(python_settings) then
			return
		end

		config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
			python = python_settings,
		})
	end,
})

vim.lsp.enable({
	"lua_ls",
	"ts_ls",
	"eslint",
	"html",
	"cssls",
	"tailwindcss",
	"emmet_language_server",
	"jsonls",
	"pyright",
	"rust_analyzer",
	"clangd",
})
