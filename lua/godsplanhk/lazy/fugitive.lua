local function openCommitInBrowser()
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local file = vim.api.nvim_buf_get_name(0)

  if file == "" then
    vim.notify("No file name", vim.log.levels.WARN)
    return
  end

  local result = vim.system({
    "git",
    "blame",
    "-L",
    line .. "," .. line,
    "--porcelain",
    "--",
    file,
  }, { text = true }):wait()

  if result.code ~= 0 or not result.stdout then
    vim.notify("git blame failed", vim.log.levels.ERROR)
    return
  end

  local sha = result.stdout:match("^(%S+)")

  if not sha or sha:match("^0+$") then
    vim.notify("No commit found for this line", vim.log.levels.WARN)
    return
  end

  -- Open the commit on GitHub (via vim-rhubarb)
  vim.cmd("GBrowse " .. sha)
    end
return {
	"tpope/vim-fugitive",
	config = function()
		vim.keymap.set("n", "<leader>gs", vim.cmd.Git)

		local godsplanhk_Fugitive = vim.api.nvim_create_augroup("godsplanhk_Fugitive", {})

		local autocmd = vim.api.nvim_create_autocmd
		autocmd("BufWinEnter", {
			group = godsplanhk_Fugitive,
			pattern = "*",
			callback = function()
				if vim.bo.ft ~= "fugitive" then
					return
				end

				local bufnr = vim.api.nvim_get_current_buf()
				local opts = { buffer = bufnr, remap = false }
				vim.keymap.set("n", "<leader>p", function()
					vim.cmd.Git("push")
				end, opts)

				-- rebase always
				vim.keymap.set("n", "<leader>P", function()
					vim.cmd.Git({ "pull", "--rebase" })
				end, opts)

				-- NOTE: It allows me to easily set the branch i am pushing and any tracking
				-- needed if i did not set the branch up correctly
				vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts)
			end,
		})

		vim.keymap.set("n", "<leader>gd", "<cmd>Gdiffsplit!<CR>")
		vim.keymap.set("n", "gu", "<cmd>diffget //2<CR>")
		vim.keymap.set("n", "gh", "<cmd>diffget //3<CR>")
        vim.keymap.set("n", "<leader>gco", openCommitInBrowser)
        vim.keymap.set("x", "<leader>gly", ":'<,'>GBrowse!<CR>")
	end,
}
