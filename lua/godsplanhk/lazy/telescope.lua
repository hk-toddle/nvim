return {
	"nvim-telescope/telescope.nvim",

	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope-live-grep-args.nvim",
	},
	extensions = {
		fzf = {
			fuzzy = true,
			override_generic_sorter = true,
			override_file_sorter = true,
			case_mode = "smart_mode",
		},
	},

	config = function()
		local telescope = require("telescope")
		telescope.setup({
			defaults = {
				path_display = { filename_first = { reverse_directories = true } },
				layout_strategy = "vertical",
				preview = true,
				file_ignore_patterns = { "unused.*", "web%-infra", "archived" },
			},
		})

		telescope.load_extension("live_grep_args")
		telescope.load_extension("fzf")

		local builtin = require("telescope.builtin")
		vim.keymap.set("n", "<leader>pf", builtin.find_files, {})

		vim.keymap.set("n", "<leader>prf", function()
			builtin.find_files({ cwd = vim.fn.expand("%:p:h") })
		end)
		vim.keymap.set("n", "<leader>pn", function()
			builtin.find_files({ cwd = "~/.config/nvim" })
		end)
		vim.keymap.set("n", "<leader>pN", function()
			local actions = require("telescope.actions")
			builtin.find_files({
				prompt_title = "Notes",
				cwd = "~/personal/notes",
				attach_mappings = function()
					-- <CR> opens the picked note in a new tab.
					actions.select_default:replace(actions.select_tab)
					return true
				end,
			})
		end, { desc = "Telescope: open note in new tab" })
		vim.keymap.set("n", "<C-p>", builtin.git_files, {})
		vim.keymap.set("n", "<leader>pws", function()
			local word = vim.fn.expand("<cword>")
			builtin.grep_string({ search = word })
		end)
		vim.keymap.set("v", "<leader>pws", function()
			local text = vim.fn.getregion(vim.fn.getpos("."), vim.fn.getpos("v"), { type = "v" })
			builtin.grep_string({ search = table.concat(text, " ") })
		end)
		vim.keymap.set("n", "<leader>pWs", function()
			local word = vim.fn.expand("<cWORD>")
			builtin.grep_string({ search = word })
		end)
		vim.keymap.set("v", "<leader>cfs", function()
			local text = vim.fn.getregion(vim.fn.getpos("."), vim.fn.getpos("v"), { type = "v" })
			builtin.find_files({ search_file = table.concat(text, " ") })
		end)
		vim.keymap.set("n", "<leader>ps", function()
			builtin.grep_string({ search = vim.fn.input("Grep > ") })
		end)
		vim.keymap.set("n", "<leader>vh", builtin.help_tags, {})
		vim.keymap.set("n", "<leader>fg", telescope.extensions.live_grep_args.live_grep_args, {})
		vim.keymap.set("n", "<leader>fm", function()
			telescope.extensions.live_grep_args.live_grep_args({
				default_text = "--multiline --multiline-dotall ",
			})
		end, { desc = "Telescope: multiline live grep" })
		vim.keymap.set("n", "<leader>tr", builtin.resume, {})
		vim.keymap.set("n", "<leader>tb", builtin.buffers, {})
		vim.keymap.set("n", "<leader>td", builtin.diagnostics, {})
		vim.keymap.set("n", "<leader>gcb", builtin.git_branches, {})
	end,
}
