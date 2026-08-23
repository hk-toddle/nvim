return {
	{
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
				"yaml",
				"scss",
				"markdown",
				"markdown_inline",
			}

			local function start(buf)
				if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].buftype ~= "" then
					return
				end
				local ok = pcall(vim.treesitter.start, buf)
				if not ok then
					vim.bo[buf].syntax = "ON"
				end
			end

			local group = vim.api.nvim_create_augroup("HKTreesitter", { clear = true })
			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function(args)
					start(args.buf)
				end,
			})
			vim.api.nvim_create_autocmd("User", {
				pattern = "VeryLazy",
				group = group,
				once = true,
				callback = function()
					require("nvim-treesitter").install(parsers):await(function()
						for _, buf in ipairs(vim.api.nvim_list_bufs()) do
							start(buf)
						end
					end)
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("treesitter-context").setup({
				enable = true, -- Enable this plugin (Can be enabled/disabled later via commands)
				multiwindow = false, -- Enable multiwindow support.
				max_lines = 0, -- How many lines the window should span. Values <= 0 mean no limit.
				min_window_height = 0, -- Minimum editor window height to enable context. Values <= 0 mean no limit.
				line_numbers = true,
				multiline_threshold = 20, -- Maximum number of lines to show for a single context
				trim_scope = "outer", -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
				mode = "cursor", -- Line used to calculate context. Choices: 'cursor', 'topline'
				-- Separator between context and content. Should be a single character string, like '-'.
				-- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
				separator = nil,
				zindex = 20, -- The Z-index of the context window
				on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
			})
		end,
	},
}
