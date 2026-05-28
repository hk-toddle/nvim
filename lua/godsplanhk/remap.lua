vim.g.mapleader = " "
local explore_at_file = '<Cmd>lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<CR>'
vim.keymap.set("n", "<leader>pv", '<Cmd>lua MiniFiles.open()<CR>')
vim.keymap.set("n", "<leader>fv", explore_at_file);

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

vim.keymap.set("n", "<leader>cf", "<cmd>let @+ = expand(\"%\")<CR>")

vim.keymap.set("n", "<leader><leader>", function()
	vim.cmd("so")
end)
vim.keymap.set("n", '<C-t>h', "<cmd>tabprevious<CR>" )
vim.keymap.set("n", '<C-t>l', "<cmd>tabnext<CR>" )
vim.keymap.set("n", '<C-t>n', "<cmd>tabnew<CR>" )

vim.api.nvim_create_user_command("FindCall", function(opts)
  local arg = opts.args
  local cmd = string.format(
    [[ast-grep run --pattern "functionCall($$$ARGS)" --where "ARGS.some(a => a.text() == \"%s\")" --lang js --color never]],
    arg
  )

  vim.fn.setqflist({}, ' ', {
    title = 'ast-grep search',
    lines = vim.fn.systemlist(cmd),
  })
  vim.cmd("copen")
end, { nargs = 1 })
