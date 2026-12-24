local group = vim.api.nvim_create_augroup("user-config", { clear = true })
local au = function(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

au("TextYankPost", {
  desc = "Highlight yanked text",
  callback = function() vim.hl.on_yank() end,
})

au("BufReadPost", {
  desc = "Restore cursor position",
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lines = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lines and vim.bo[ev.buf].filetype ~= "gitcommit" then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

au("VimResized", {
  desc = "Equalize splits on resize",
  command = "tabdo wincmd =",
})

au("FileType", {
  desc = "Close helper windows with q",
  pattern = { "help", "qf", "checkhealth", "man", "lspinfo", "nvim-pack" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true })
  end,
})

au("FileType", {
  desc = "Blood uses // line comments (gc)",
  pattern = "blood",
  callback = function(ev) vim.bo[ev.buf].commentstring = "// %s" end,
})

au("FileType", {
  desc = "Wrap long lines in Markdown, breaking between words",
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- Language-specific indentation
au("FileType", {
  pattern = { "elixir", "eelixir", "heex", "haskell", "ocaml", "ocaml_interface", "unison", "lua" },
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})
