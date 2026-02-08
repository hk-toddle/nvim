return {
  "pwntester/octo.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
    -- You can choose one of the following optionally:
    -- "ibhagwan/fzf-lua",
    -- "folke/snacks.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  config = function()
    require("octo").setup({enable_builtin = true})
  end,
  cmd = { "Octo" }, -- optional: lazy-load on :Octo command
  keys = {
    { "<leader>go", "<cmd>Octo<cr>", desc = "Open Octo" }
  },
}

