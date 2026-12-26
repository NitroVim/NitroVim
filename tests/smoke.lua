-- Headless smoke tests for NitroVim.
-- Run with: nvim --headless -c "luafile tests/smoke.lua"

local function fail(message)
  error(message, 2)
end

local function assert_true(value, message)
  if not value then
    fail(message or "expected condition to be true")
  end
end

local function assert_equal(actual, expected, message)
  if actual ~= expected then
    fail(("%s\n  expected: %s\n  actual:   %s"):format(
      message or "values differ",
      vim.inspect(expected),
      vim.inspect(actual)
    ))
  end
end

local function wait_for(description, predicate, timeout)
  if not vim.wait(timeout or 30000, predicate, 50) then
    fail("timed out waiting for " .. description)
  end
end

local function lazy_plugin(name)
  return require("lazy.core.config").plugins[name]
end

local function plugin_loaded(name)
  local plugin = lazy_plugin(name)
  return plugin ~= nil and plugin._.loaded ~= nil
end

local function spec_name(spec)
  if spec.name then
    return spec.name
  end

  local repo = spec[1]
  if repo:sub(1, 4) == "http" or repo:sub(1, 4) == "git@" then
    repo = repo:gsub("%.git$", "")
  end
  return repo:match("([^/]+)$") or repo
end

local function check_plugin_specs()
  local root = vim.fn.getcwd()
  local files = vim.fn.glob(root .. "/lua/nitro/plugins/**/*.lua", false, true)
  local spec_files = {}
  for _, file in ipairs(files) do
    if not file:match("/init%.lua$") then
      spec_files[#spec_files + 1] = file
    end
  end
  table.sort(spec_files)
  assert_true(#spec_files > 0, "no plugin spec files found under lua/nitro/plugins")

  local expected = {}
  for _, file in ipairs(spec_files) do
    local chunk, load_err = loadfile(file)
    if not chunk then
      fail(("failed to load spec file %s: %s"):format(file, load_err))
      return
    end

    local ok, spec = pcall(chunk)
    assert_true(ok, ("failed to execute spec file %s: %s"):format(file, spec))
    assert_true(
      type(spec) == "table",
      ("spec file %s did not return a table (got %s)"):format(file, type(spec))
    )
    assert_true(
      type(spec[1]) == "string" and spec[1]:find("/", 1, true) ~= nil,
      ("spec file %s does not declare a valid plugin repository: %s"):format(file, vim.inspect(spec[1]))
    )

    local name = spec_name(spec)
    assert_true(
      expected[name] == nil,
      ("duplicate plugin spec %q in %s and %s"):format(name, expected[name] or "", file)
    )
    expected[name] = file
  end

  local plugins = require("lazy.core.config").plugins
  local loaded_count = vim.tbl_count(plugins)
  for name, file in pairs(expected) do
    assert_true(
      plugins[name] ~= nil,
      ("spec file %s was not imported by lua/nitro/plugins/init.lua (missing %q)"):format(file, name)
    )
  end

  assert_true(
    loaded_count >= #spec_files,
    ("expected at least %d resolved plugins, got %d"):format(#spec_files, loaded_count)
  )

  return #spec_files, loaded_count
end

local function check_health()
  vim.cmd("checkhealth vim.deprecated")

  local output = ""
  local function health_output()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "checkhealth" then
        local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
        if text ~= "" then
          return text
        end
      end
    end
    return nil
  end

  wait_for("checkhealth vim.deprecated to finish", function()
    output = health_output() or ""
    return output:find("No deprecated functions detected", 1, true) ~= nil
      or output:find("is deprecated", 1, true) ~= nil
  end)

  assert_true(
    output:find("No deprecated functions detected", 1, true) ~= nil,
    "checkhealth vim.deprecated reported deprecated functions:\n" .. output
  )
end

local function check_verylazy()
  vim.cmd("doautocmd User VeryLazy")

  wait_for("VeryLazy plugins to load", function()
    return package.loaded["lualine"] ~= nil
      and package.loaded["bufferline"] ~= nil
      and package.loaded["notify"] ~= nil
      and package.loaded["nvim-surround"] ~= nil
      and package.loaded["transparent"] ~= nil
  end)

  for _, name in ipairs({
    "lualine.nvim",
    "bufferline.nvim",
    "nvim-notify",
    "nvim-surround",
    "noice.nvim",
    "transparent.nvim",
  }) do
    wait_for(name .. " plugin load state", function()
      return plugin_loaded(name)
    end)
  end

  assert_equal(vim.o.laststatus, 3, "laststatus should be 3 to avoid duplicate statuslines")
  assert_equal(vim.o.showtabline, 2, "showtabline should be 2")
end

local function check_filetype_open()
  local tmp = vim.fn.tempname()
  vim.fn.mkdir(tmp, "p")

  local function edit_file(name, lines)
    local path = tmp .. "/" .. name
    vim.fn.writefile(lines, path)
    vim.cmd("edit " .. vim.fn.fnameescape(path))
    return path
  end

  edit_file("smoke.lua", { "local value = 1", "return value" })
  assert_equal(vim.bo.filetype, "lua", "Lua filetype detection failed")
  wait_for("nvim-treesitter to load for Lua", function()
    return plugin_loaded("nvim-treesitter")
  end)

  edit_file("smoke.md", { "# Smoke Test", "", "Markdown fixture" })
  assert_equal(vim.bo.filetype, "markdown", "Markdown filetype detection failed")
  wait_for("render-markdown to load for Markdown", function()
    return plugin_loaded("render-markdown.nvim") and package.loaded["render-markdown"] ~= nil
  end)

  edit_file("smoke.mdx", { "# Smoke MDX", "", "export const value = 1" })
  assert_equal(vim.bo.filetype, "mdx", "MDX filetype detection failed")
  wait_for("mdx.nvim to load for MDX", function()
    return plugin_loaded("mdx.nvim")
  end)

  vim.fn.delete(tmp, "rf")
end

local function main()
  assert_equal(vim.fn.has("nvim-0.12"), 1, "NitroVim requires Neovim 0.12+")

  local spec_count, plugin_count = check_plugin_specs()
  print(("OK plugin specs: %d files imported, %d plugins resolved"):format(spec_count, plugin_count))

  check_health()
  print("OK checkhealth vim.deprecated")

  check_verylazy()
  print("OK VeryLazy plugin loading")

  check_filetype_open()
  print("OK filetypes: lua, markdown, mdx")
end

local ok, err = xpcall(main, debug.traceback)
if not ok then
  io.stderr:write("\nSMOKE TESTS FAILED\n" .. tostring(err) .. "\n")
  vim.cmd("cquit 1")
else
  print("All smoke tests passed")
  vim.cmd("qa!")
end
