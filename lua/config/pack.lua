-- All plugins are declared here, so the first install happens in parallel.
-- Their setup lives in lua/plugins/*.lua.

-- Build hooks. They must be registered before vim.pack.add().
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user-pack-hooks", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
      vim.cmd("TSUpdate")
    end
  end,
})

local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  -- UI
  { src = gh("catppuccin/nvim"), name = "catppuccin" },
  gh("echasnovski/mini.nvim"),
  gh("folke/which-key.nvim"),
  gh("folke/snacks.nvim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("sindrets/diffview.nvim"),
  gh("tpope/vim-fugitive"),
  gh("folke/todo-comments.nvim"),
  gh("folke/trouble.nvim"),

  -- Editing
  gh("NMAC427/guess-indent.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("nvim-treesitter/nvim-treesitter-context") },

  -- Completion
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  gh("rafamadriz/friendly-snippets"),

  -- LSP and tools
  gh("neovim/nvim-lspconfig"),
  gh("mason-org/mason.nvim"),
  gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
  gh("j-hui/fidget.nvim"),
  gh("folke/lazydev.nvim"),
  gh("stevearc/conform.nvim"),
}, { confirm = false })

vim.api.nvim_create_user_command("PackUpdate", function() vim.pack.update() end, { desc = "Update plugins" })
vim.api.nvim_create_user_command("PackClean", function()
  local stale = vim.iter(vim.pack.get())
    :filter(function(p) return not p.active end)
    :map(function(p) return p.spec.name end)
    :totable()
  if #stale == 0 then return vim.notify("No unused plugins") end
  vim.pack.del(stale)
end, { desc = "Remove plugins no longer in config" })
