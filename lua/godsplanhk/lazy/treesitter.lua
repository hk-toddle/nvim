return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	init = function()
		local parsers = {
			"lua",
			"query",
			"javascript",
			"typescript",
			"python",
			"cpp",
			"html",
			"css",
			"json",
			"tsx",
			"gitignore",
			"gitignore",
			"yaml",
		}
		local group = vim.api.nvim_create_augroup("HKTreesitter", { clear = true })
		vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
			group = group,
			callback = function()
				if vim.bo.buftype ~= "" then
					return
				end
				pcall(vim.treesitter.start, 0)
			end,
		})
		vim.api.nvim_create_autocmd("User", {
			pattern = "VeryLazy",
			group = group,
			once = true,
			callback = function()
				require("nvim-treesitter").install(parsers)
			end,
		})
	end,
}
