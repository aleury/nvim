local o = vim.opt

-- Indentation (guess-indent adjusts per file)
o.expandtab = true
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.smartindent = true
o.breakindent = true

-- UI
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.showmode = false
o.termguicolors = true
o.scrolloff = 10
o.sidescrolloff = 8
o.wrap = false
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.fillchars = { eob = " " }
o.winborder = "rounded"
o.pumheight = 12
o.laststatus = 3

-- Behavior
o.mouse = "a"
o.undofile = true
o.confirm = true
o.updatetime = 250
o.timeoutlen = 300
o.splitright = true
o.splitbelow = true
o.inccommand = "split"
o.ignorecase = true
o.smartcase = true
o.completeopt = { "menu", "menuone", "noselect", "popup" }

-- Folding: treesitter when available (set in plugins/treesitter.lua), open by default
o.foldlevel = 99
o.foldlevelstart = 99
o.foldmethod = "indent"

vim.schedule(function()
  o.clipboard = "unnamedplus"
end)

-- Filetypes Neovim doesn't detect on its own
vim.filetype.add({
  extension = { blood = "blood" },
})

-- Diagnostics: inline, like Zed
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 2, source = "if_many" },
  float = { border = "rounded", source = "if_many" },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  } or true,
})
