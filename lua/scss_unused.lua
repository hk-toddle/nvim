-- scss_unused.lua
--
-- Find unused CSS-module class selectors in the current .scss file and load
-- them into the quickfix list.
--
-- How it decides "unused":
--   1. Collect every class selector defined in the current .scss file
--      (only from selector lines, so `0.5rem` etc. never counts).
--   2. Find the JS/TS files that import this .scss and the local alias each
--      uses (`import classes from "./Foo.scss"` -> alias `classes`).
--   3. A class is USED if any importer references it as `alias.name`,
--      `alias["name"]` or `alias['name']`. Everything else is unused.
--
-- Usage:
--   :ScssUnused        (run on the current .scss buffer)
--   :lua require("scss_unused").run()

local M = {}

local uv = vim.loop

-- ---------------------------------------------------------------------------
-- helpers
-- ---------------------------------------------------------------------------

local function notify(msg, level)
  vim.notify("[scss_unused] " .. msg, level or vim.log.levels.INFO)
end

-- Lua-pattern-escape an arbitrary string.
local function esc(s)
  return (s:gsub("([^%w])", "%%%1"))
end

local function read_file(path)
  local fd = io.open(path, "r")
  if not fd then
    return nil
  end
  local content = fd:read("*a")
  fd:close()
  return content
end

-- Is this line part of a selector (vs. a property/value line)?
-- Selector lines either open a block (`{`) or continue a selector list (`,`).
local function is_selector_line(line)
  if line:find("{", 1, true) then
    return true
  end
  local trimmed = line:gsub("%s+$", "")
  return trimmed:sub(-1) == ","
end

-- Extract class names + their column from a selector line.
-- Skips a `.` preceded by a digit so decimals in the (rare) inline value are
-- never mistaken for a class.
local function classes_in_line(line)
  local found = {}
  local init = 1
  while true do
    local s, e, name = line:find("%.([%a_][%w_%-]*)", init)
    if not s then
      break
    end
    local prev = s > 1 and line:sub(s - 1, s - 1) or ""
    if not prev:match("%d") then
      table.insert(found, { name = name, col = s })
    end
    init = e + 1
  end
  return found
end

-- ---------------------------------------------------------------------------
-- core
-- ---------------------------------------------------------------------------

-- Parse the current buffer for defined classes.
-- Returns: ordered list of { name, lnum, col } (first definition wins).
local function defined_classes(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local seen = {}
  local ordered = {}
  for i, line in ipairs(lines) do
    if is_selector_line(line) then
      for _, hit in ipairs(classes_in_line(line)) do
        if not seen[hit.name] then
          seen[hit.name] = true
          table.insert(ordered, { name = hit.name, lnum = i, col = hit.col })
        end
      end
    end
  end
  return ordered
end

-- Files (js/jsx/ts/tsx) that mention this scss basename, via ripgrep.
local function importer_files(basename)
  if vim.fn.executable("rg") ~= 1 then
    return nil, "ripgrep (rg) not found on PATH"
  end
  local cmd = {
    "rg",
    "-l",
    "--fixed-strings",
    "-g",
    "*.{js,jsx,ts,tsx}",
    basename,
  }
  local out = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 and #out == 0 then
    return {}
  end
  return out
end

-- Aliases that import this exact scss file from a given importer's content.
-- e.g. `import classes from "./Foo.scss"` -> { "classes" }
local function aliases_for(content, basename)
  local aliases = {}
  local pat = 'import%s+([%w_]+)%s+from%s+["\'][^"\']*'
    .. esc(basename)
    .. '["\']'
  for alias in content:gmatch(pat) do
    aliases[alias] = true
  end
  return aliases
end

-- Build the set of class names actually referenced across importer files.
local function used_classes(basename, files)
  local used = {}
  for _, path in ipairs(files) do
    local content = read_file(path)
    if content then
      local aliases = aliases_for(content, basename)
      -- Fallback: file mentions the scss but no alias matched (e.g. side-effect
      -- import or unusual formatting) -> assume the dominant `classes` alias.
      if next(aliases) == nil then
        aliases["classes"] = true
      end
      for alias in pairs(aliases) do
        local a = esc(alias)
        for name in content:gmatch(a .. "%.([%w_%-]+)") do
          used[name] = true
        end
        for name in content:gmatch(a .. "%[[\"']([%w_%-]+)[\"']%]") do
          used[name] = true
        end
      end
    end
  end
  return used
end

function M.run()
  local bufnr = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(bufnr)

  if not path:match("%.scss$") then
    notify("current buffer is not a .scss file", vim.log.levels.WARN)
    return
  end

  local basename = vim.fn.fnamemodify(path, ":t")

  local defined = defined_classes(bufnr)
  if #defined == 0 then
    notify("no class selectors found in " .. basename)
    vim.fn.setqflist({}, "r")
    return
  end

  local files, err = importer_files(basename)
  if err then
    notify(err, vim.log.levels.ERROR)
    return
  end

  local used = used_classes(basename, files)

  local items = {}
  for _, cls in ipairs(defined) do
    if not used[cls.name] then
      table.insert(items, {
        filename = path,
        lnum = cls.lnum,
        col = cls.col,
        text = "unused class ." .. cls.name,
        type = "W",
      })
    end
  end

  vim.fn.setqflist({}, "r", {
    title = "Unused SCSS classes: " .. basename,
    items = items,
  })

  if #items == 0 then
    notify(
      ("no unused classes in %s (%d defined, %d importer file(s))"):format(
        basename,
        #defined,
        #files
      )
    )
    return
  end

  vim.cmd("copen")
  notify(
    ("%d unused class(es) in %s (checked %d importer file(s))"):format(
      #items,
      basename,
      #files
    )
  )
end

vim.api.nvim_create_user_command("ScssUnused", function()
  M.run()
end, { desc = "List unused CSS-module classes of the current .scss in quickfix" })

return M
