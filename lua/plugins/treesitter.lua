-- nvim-treesitter (main branch) only installs parsers and queries.
-- Highlighting, folds and indent are started per buffer below.
-- Building parsers needs the `tree-sitter` CLI. Mason installs it (see plugins/lsp.lua).

-- Parsers nvim-treesitter doesn't ship. It rebuilds its parser list on every TSUpdate
-- (including during setup), so they are re-added from this autocmd.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("user-treesitter-parsers", { clear = true }),
  pattern = "TSUpdate",
  callback = function()
    -- Blood: the generated-parser mirror of editors/tree-sitter/ in anomalyco/blood.
    -- Bump the revision to pick up grammar changes, then :TSUpdate blood.
    require("nvim-treesitter.parsers").blood = {
      install_info = {
        url = "https://github.com/anomalyco/tree-sitter-blood",
        revision = "53868306130cb4039580b2d12bf9d57684f93ab8",
        queries = "queries",
      },
      tier = 3,
    }
  end,
})

local ts = require("nvim-treesitter")
ts.setup({})

local ensure = {
  -- your languages
  "elixir", "heex", "eex", "erlang",
  "rust", "toml",
  "haskell",
  "ocaml", "ocaml_interface", "menhir",
  "unison",
  "scala",
  "blood",
  "python",
  "fish",
  -- general
  "bash", "lua", "luadoc", "vim", "vimdoc", "query", "regex", "comment",
  "markdown", "markdown_inline", "json", "yaml", "diff",
  "gitcommit", "git_rebase", "make", "just",
}

local function install()
  local installed = ts.get_installed()
  local missing = vim.tbl_filter(function(l) return not vim.list_contains(installed, l) end, ensure)
  if #missing > 0 then ts.install(missing) end
end

if vim.fn.executable("tree-sitter") == 1 then
  install()
else
  -- First run: wait for Mason to install tree-sitter-cli
  vim.api.nvim_create_autocmd("User", {
    pattern = "MasonToolsUpdateCompleted",
    once = true,
    callback = function() vim.schedule(install) end,
  })
end

-- build.sbt files are Scala
vim.treesitter.language.register("scala", "sbt")

-- Languages where nvim-treesitter's (experimental) indent works better than the regex indent
local ts_indent = { elixir = true, heex = true, rust = true, python = true, fish = true, lua = true, unison = true, blood = true }

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or not pcall(vim.treesitter.start, ev.buf, lang) then return end
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    if ts_indent[lang] then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
