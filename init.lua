-- Neovim config (Neovim 0.12+)
--
-- Layout:
--   lua/config/   core editor settings (options, keymaps, autocmds)
--   lua/plugins/  plugin setup, loaded in order below
--   after/lsp/    per-server overrides. They go in after/ so they load after
--                 nvim-lspconfig's lsp/ files and take precedence over them.
--
-- Plugins are managed by the built-in `vim.pack`. Versions are pinned in
-- nvim-pack-lock.json. Update with :PackUpdate.

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Set to true if your terminal uses a Nerd Font.
vim.g.have_nerd_font = false

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.pack")

require("plugins.ui")
require("plugins.editor")
require("plugins.completion")
require("plugins.lsp") -- before treesitter: Mason provides the tree-sitter CLI
require("plugins.treesitter")
require("plugins.format")
