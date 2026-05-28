return {
  "nvim-telescope/telescope.nvim",
  config = function()
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local conf = require("telescope.config").values

    function _G.AstGrepTelescope(pattern)
      local results = vim.fn.systemlist(
        "ast-grep run -p '" .. pattern .. "' --json=stream ."
      )

      local entries = {}

      for _, line in ipairs(results) do
        local ok, decoded = pcall(vim.json.decode, line)
        if ok and decoded then
          table.insert(entries, {
            filename = decoded.file,
            lnum = decoded.range.start.line + 1,
            col = decoded.range.start.column + 1,
            text = decoded.text,
          })
        end
      end

      pickers.new({}, {
        prompt_title = "ast-grep",
        finder = finders.new_table({
          results = entries,
          entry_maker = function(entry)
            return {
              value = entry,
              display = entry.filename .. ":" .. entry.lnum .. " " .. entry.text,
              ordinal = entry.text,
              filename = entry.filename,
              lnum = entry.lnum,
              col = entry.col,
            }
          end,
        }),
        previewer = conf.grep_previewer({}),
        sorter = conf.generic_sorter({}),
      }):find()
    end

    vim.keymap.set("n", "<leader>atg", function()
      local pattern = vim.fn.input("ast-grep pattern: ")
      AstGrepTelescope(pattern)
    end)
  end,
}
