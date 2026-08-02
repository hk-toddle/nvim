local function rg_finder(build_args)
	---@type snacks.picker.finder
	return function(opts, ctx)
		local query = ctx.filter.search or ""
		if query == "" then
			return function() end
		end

		local args = build_args(query)
		if not args then
			return function() end
		end

		local cwd = vim.fs.normalize(opts.cwd or vim.uv.cwd())

		return require("snacks.picker.source.proc").proc(
			ctx:opts({
				notify = false,
				cmd = "rg",
				args = args,
				transform = function(item)
					local file, line, col, text = item.text:match("^(.-):(%d+):(%d+):(.*)$")
					if not file then
						file, line, text = item.text:match("^(.-):(%d+):(.*)$")
						col = "1"
					end
					if not file then
						return false
					end
					item.cwd = cwd
					item.file = file
					item.pos = { tonumber(line), tonumber(col) - 1 }
					item.line = text
				end,
			}),
			ctx
		)
	end
end

local BASE_ARGS = {
	"--color=never",
	"--no-heading",
	"--with-filename",
	"--line-number",
	"--column",
	"--smart-case",
}

local function multigrep_args(prompt)
	local flags, groups, cur = {}, {}, {}
	for tok in prompt:gmatch("%S+") do
		if tok:sub(1, 1) == "-" then
			table.insert(flags, tok)
		elseif tok == "|" then
			table.insert(groups, cur)
			cur = {}
		else
			table.insert(cur, tok)
		end
	end
	table.insert(groups, cur)

	local pattern, pcre2
	if #groups == 1 and #groups[1] == 1 and groups[1][1]:sub(1, 1) ~= "!" then
		pattern, pcre2 = groups[1][1], false
	else
		local group_pats = {}
		for _, g in ipairs(groups) do
			local parts = {}
			for _, tok in ipairs(g) do
				if tok:sub(1, 1) == "!" then
					local body = tok:sub(2)
					if body ~= "" then
						table.insert(parts, "(?!.*" .. body .. ")")
					end
				else
					table.insert(parts, "(?=.*" .. tok .. ")")
				end
			end
			if #parts > 0 then
				table.insert(group_pats, table.concat(parts, ""))
			end
		end
		if #group_pats == 0 then
			return nil
		end
		pattern = "^(?:" .. table.concat(group_pats, "|") .. ").*$"
		pcre2 = true
	end

	local args = vim.deepcopy(BASE_ARGS)
	if pcre2 then
		table.insert(args, "-P")
	end
	vim.list_extend(args, flags)
	vim.list_extend(args, { "-e", pattern })
	return args
end

local function proximitygrep_args(prompt)
	local flags, range, words = {}, nil, {}
	for tok in prompt:gmatch("%S+") do
		if tok:sub(1, 1) == "-" then
			table.insert(flags, tok)
		elseif range == nil and tok:match("^%d+$") then
			range = tonumber(tok)
		else
			table.insert(words, tok)
		end
	end
	if range == nil or #words == 0 then
		return nil
	end

	local pattern = "(?m)^(?=[^\\n]*(?:" .. table.concat(words, "|") .. "))"
	for _, w in ipairs(words) do
		pattern = pattern .. "(?=(?:[^\\n]*\\n){0," .. range .. "}[^\\n]*" .. w .. ")"
	end

	local args = vim.deepcopy(BASE_ARGS)
	vim.list_extend(args, { "-P", "-U" })
	vim.list_extend(args, flags)
	vim.list_extend(args, { "-e", pattern })
	return args
end
local function grep_for(search)
	if vim.trim(search or "") == "" then
		vim.notify("Nothing to grep for", vim.log.levels.WARN)
		return
	end
	Snacks.picker.grep({ search = search, live = false, regex = false })
end

return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		picker = {
			enabled = true,
			ui_select = true,
			win = {
				input = {
					wo = { scrollbind = false, cursorbind = false },
					keys = {
						["<a-n>"] = { "cycle_layouts", mode = { "i", "n" } },
						["<a-p>"] = { "cycle_preview", mode = { "i", "n" } },
					},
				},
				list = {
					wo = { scrollbind = false, cursorbind = false },
				},
				preview = {
					wo = { scrollbind = false, cursorbind = false },
				},
			},
			actions = {
				cycle_layouts = function(picker)
					require("utils.snacks_picker").set_next_preferred_layout(picker)
				end,
				cycle_preview = function(picker)
					require("utils.snacks_picker").cyclePreviewSizes(picker)
				end,
			},
			sources = {
				multigrep = {
					finder = rg_finder(multigrep_args),
					format = "file",
					live = true,
					supports_live = true,
					title = "Multigrep (AND / OR / !NOT)",
				},
				proximity_grep = {
					finder = rg_finder(proximitygrep_args),
					format = "file",
					live = true,
					supports_live = true,
					title = "Proximity grep (<N> word1 word2 ...)",
				},
			},
			layout = {
				preset = function()
					return require("utils.snacks_picker").preferred_layout()
				end,
			},
		},
	},
	config = function(_, opts)
		require("utils.snacks_picker")
		require("snacks").setup(opts)
	end,

	keys = {

		{
			"<leader>pf",
			function()
				Snacks.picker.files()
			end,
			"Files",
		},

		{
			"<leader>prf",
			function()
				Snacks.picker.files({ cwd = vim.fn.expand("%:p:h") })
			end,
			"Files in current file's dir",
		},

		{
			"<leader>pn",
			function()
				Snacks.picker.files({ cwd = vim.fn.expand("~/.config/nvim") })
			end,
			"Files in nvim config",
		},

		{
			"<leader>pN",
			function()
				Snacks.picker.files({
					cwd = vim.fn.expand("~/personal/notes"),
					title = "Notes",
					confirm = "edit_tab",
				})
			end,
			"Open note in new tab",
		},

		{
			"<C-p>",
			function()
				Snacks.picker.git_files()
			end,
			"Git files",
		},

		{
			"<leader>pws",
			function()
				grep_for(vim.fn.expand("<cword>"))
			end,
			"Grep word under cursor",
		},

		["<leader>pws"] = {
			function()
				local text = vim.fn.getregion(vim.fn.getpos("."), vim.fn.getpos("v"), { type = "v" })
				grep_for(table.concat(text, " "))
			end,
			mode = { "v" },
		},

		{
			"<leader>pWs",
			function()
				grep_for(vim.fn.expand("<cWORD>"))
			end,
			"Grep WORD under cursor",
		},

		{
			"<leader>cfs",
			function()
				local text = vim.fn.getregion(vim.fn.getpos("."), vim.fn.getpos("v"), { type = "v" })
				Snacks.picker.files({ pattern = table.concat(text, " ") })
			end,
			"Find files by selection",
		},

		{
			"<leader>ps",
			function()
				grep_for(vim.fn.input("Grep > "))
			end,
			"Grep prompted string",
		},

		{
			"<leader>vh",
			function()
				Snacks.picker.help()
			end,
			"Help tags",
		},

		{
			"<leader>fg",
			function()
				Snacks.picker.grep()
			end,
			"Live grep",
		},

		{
			"<leader>fm",
			function()
				Snacks.picker.grep({ args = { "--multiline", "--multiline-dotall" } })
			end,
			"Multiline live grep",
		},

		{
			"<leader>fa",
			function()
				Snacks.picker.pick("multigrep")
			end,
			"AND/OR/NOT live grep",
		},

		{
			"<leader>fA",
			function()
				Snacks.picker.pick("proximity_grep", { live = true, search = "20 " })
			end,
			"Proximity grep (<N> words within N lines)",
		},

		{
			"<leader>tr",
			function()
				Snacks.picker.resume()
			end,
			"Resume last picker",
		},

		{
			"<leader>tb",
			function()
				Snacks.picker.buffers()
			end,
			"Buffers",
		},

		{
			"<leader>td",
			function()
				Snacks.picker.diagnostics()
			end,
			"Diagnostics",
		},

		{
			"<leader>gcb",
			function()
				Snacks.picker.git_branches()
			end,
			"Git branches",
		},
	},
}
