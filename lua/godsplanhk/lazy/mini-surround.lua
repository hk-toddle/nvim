return {
	"nvim-mini/mini.nvim",
	config = function()
		require("mini.comment").setup()
		require("mini.pairs").setup()
		require("mini.surround").setup()
        require("mini.files").setup()
		require("mini.statusline").setup({
			content = {
				active = function()
					-- First row: always visible info
					local row1 = table.concat({
						"%f", -- filename
						"%y", -- filetype
						"%m", -- modified flag
					}, " | ")

					-- Second row: git branch, only if present
					local branch = vim.b.gitsigns_head or ""
					local short_name = branch:match("([^/]+)$") or branch

                    local max_width = 20
					-- Truncate to max_width if needed
					if #short_name > max_width then
						short_name = short_name:sub(1, max_width) .. "…"
					end
					local row2 = ""
					if branch ~= "" then
						row2 = " " .. short_name
					end

					-- Combine rows
					return row1 .. "\n" .. row2
				end,
			},
		})
	end,
	version = "*",
}
