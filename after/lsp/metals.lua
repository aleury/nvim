-- Scala: Metals (install with `cs install metals`).
-- Merged on top of nvim-lspconfig's lsp/metals.lua, which provides cmd and init_options.

-- Checked in order: a build file wins over scala-cli markers.
local root_groups = {
  { "build.sbt", "build.mill", "build.sc", "build.gradle", "build.gradle.kts", "pom.xml" },
  { "project.scala", ".bsp", ".scala-build" }, -- scala-cli
}

return {
  filetypes = { "scala", "sbt" },

  -- nvim-lspconfig only looks for build files, so scala-cli projects got no root.
  -- Fall back to the file's directory, where Metals offers to start scala-cli.
  root_dir = function(bufnr, on_dir)
    for _, markers in ipairs(root_groups) do
      local root = vim.fs.root(bufnr, markers)
      if root then return on_dir(root) end
    end
    on_dir(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
  end,

  -- Inlay hints Metals can show (toggle with <leader>uh)
  settings = {
    metals = {
      inlayHints = {
        inferredTypes = { enable = true },
        implicitArguments = { enable = true },
        implicitConversions = { enable = true },
        typeParameters = { enable = true },
      },
    },
  },
}
