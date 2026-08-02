return {
	"pwntester/octo.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"folke/snacks.nvim",
		"nvim-tree/nvim-web-devicons",
	},
	config = function()
		require("octo").setup({ enable_builtin = true, use_local_fs = true, picker = "snacks" })
	end,
	cmd = { "Octo" }, -- optional: lazy-load on :Octo command
	keys = {
		{ "<leader>go", "<cmd>Octo<cr>", desc = "Open Octo" },
	},
}
