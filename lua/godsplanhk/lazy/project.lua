return
{
  "ahmedkhalf/project.nvim",
  config = function()
    require("project_nvim").setup {
      -- You can define detection methods here
      detection_methods = { "lsp", "pattern" },
      patterns = { ".git", "package.json", "pyproject.toml", "Makefile", "project.lua" },
    }
    require("telescope").load_extension("projects")
  end
}
