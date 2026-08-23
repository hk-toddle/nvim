vim.g.mapleader = " "
local explore_at_file = "<Cmd>lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<CR>"
vim.keymap.set("n", "<leader>pv", "<Cmd>lua MiniFiles.open()<CR>")
vim.keymap.set("n", "<leader>fv", explore_at_file)

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set("n", "=ap", "ma=ap'a")

vim.keymap.set("n", "<leader>zig", "<cmd>LspRestart<cr>")

vim.keymap.set("x", "<leader>p", [["_dP]])

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set({ "n", "v" }, "<leader>Y", [["+Y]])

vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

vim.keymap.set("i", "<C-c", "<Esc")

vim.keymap.set("n", "Q", "<nop>")

vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
vim.keymap.set("n", "<M-h>", "<cmd>silent !tmux-sessionizer -s 0 --vsplit<CR>")
vim.keymap.set("n", "<M-H>", "<cmd>silent !tmux neww tmux-sessionizer -s 0<CR>")

vim.keymap.set("n", "<leader>k", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<leader>K", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>J", "<cmd>lprev<CR>zz")

vim.keymap.set("n", "<M-s>", "<cmd>w | bd<CR>")

vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
vim.keymap.set("n", "<leader>/", [[/<C-r><C-w>/gI<CR>]])
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

vim.keymap.set("n", "<leader>ca", function()
	require("cellular-automaton").start_animation("make_it_rain")
end)

vim.keymap.set("n", "<leader>cf", '<cmd>let @+ = expand("%")<CR>')

vim.keymap.set("n", "<leader><leader>", function()
	vim.cmd("so")
end)
vim.keymap.set("n", "<C-t>h", "<cmd>tabprevious<CR>")
vim.keymap.set("n", "<C-t>l", "<cmd>tabnext<CR>")
vim.keymap.set("n", "<C-t>n", "<cmd>tabnew<CR>")

vim.keymap.set("n", "<leader>qa", function()
	local current_line = vim.api.nvim_win_get_cursor(0)[1]
	local bufnr = vim.api.nvim_get_current_buf()
	local text = vim.api.nvim_get_current_line()

	-- Append the entry to the quickfix list
	vim.fn.setqflist({ { bufnr = bufnr, lnum = current_line, text = text } }, "a")
	print("Line added to quickfix list!")
end, { desc = "Add current line to quickfix" })

vim.api.nvim_create_user_command("FindCall", function(opts)
	local arg = opts.args
	local cmd = string.format(
		[[ast-grep run --pattern "functionCall($$$ARGS)" --where "ARGS.some(a => a.text() == \"%s\")" --lang js --color never]],
		arg
	)

	vim.fn.setqflist({}, " ", {
		title = "ast-grep search",
		lines = vim.fn.systemlist(cmd),
	})
	vim.cmd("copen")
end, { nargs = 1 })

-- :DiffPair  -> open the first two DISTINCT files in the quickfix list as a
--              2-pane vertical diff in a NEW TAB (left = file 1, right = file 2).
-- :DiffPair! -> tear the diff down (diffoff! + close the diff tab).
vim.api.nvim_create_user_command("DiffPair", function(opts)
	if opts.bang then
		vim.cmd("diffoff!")
		if vim.fn.tabpagenr("$") > 1 then
			vim.cmd("tabclose")
		else
			vim.cmd("only")
		end
		return
	end

	local files, seen = {}, {}
	for _, item in ipairs(vim.fn.getqflist()) do
		if item.bufnr and item.bufnr > 0 then
			local name = vim.api.nvim_buf_get_name(item.bufnr)
			if name ~= "" and not seen[name] then
				seen[name] = true
				files[#files + 1] = name
			end
		end
	end

	if #files < 2 then
		vim.notify("DiffPair: need at least 2 distinct files in the quickfix list", vim.log.levels.WARN)
		return
	end

	local ok, err = pcall(function()
		vim.cmd("tabedit " .. vim.fn.fnameescape(files[1]))
		vim.cmd("vertical diffsplit " .. vim.fn.fnameescape(files[2]))
		vim.cmd("wincmd h")
		vim.cmd("normal! gg")
	end)
	if not ok then
		vim.notify("DiffPair: " .. tostring(err), vim.log.levels.ERROR)
	end
end, { bang = true, desc = "Diff first two distinct files in the quickfix list side-by-side (new tab)" })

local style_exts = { ".scss", ".module.scss", ".css", ".module.css", ".sass", ".less" }
local code_exts = { ".js", ".jsx", ".ts", ".tsx", ".vue", ".svelte" }

local function strip_ext(name)
	return (name:gsub("%.module%.s?css$", ""):gsub("%.%w+$", ""))
end

local function find_sibling(path, exts)
	local dir = vim.fn.fnamemodify(path, ":h")
	local stem = strip_ext(vim.fn.fnamemodify(path, ":t"))
	for _, ext in ipairs(exts) do
		local candidate = dir .. "/" .. stem .. ext
		if vim.fn.filereadable(candidate) == 1 then
			return candidate
		end
	end
end

vim.keymap.set("n", "<leader>vs", function()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		vim.notify("No file in current buffer", vim.log.levels.WARN)
		return
	end

	local is_style = path:match("%.s?[ca]ss$") or path:match("%.less$")
	local target = find_sibling(path, is_style and code_exts or style_exts)

	if not target then
		vim.notify("No sibling " .. (is_style and "component" or "stylesheet") .. " found", vim.log.levels.WARN)
		return
	end

	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)) == target then
			vim.api.nvim_set_current_win(win)
			return
		end
	end

	vim.cmd("vsplit " .. vim.fn.fnameescape(target))
end, { desc = "Open sibling stylesheet in vertical split" })

vim.keymap.set("n", "<leader>dp", "<cmd>DiffPair<CR>", { desc = "Diff pair from quickfix" })
vim.keymap.set("n", "<leader>dP", "<cmd>DiffPair!<CR>", { desc = "Tear down diff pair" })
