# nvim

My Neovim config. It needs Neovim 0.12+ and uses the built-in `vim.pack` plugin manager and
`vim.lsp.config` / `vim.lsp.enable`. Keys are set up to feel like Zed's vim mode.

See [KEYS.md](KEYS.md) for the cheat sheet.

## Install

```sh
jj git clone git@github.com:aleury/nvim.git ~/.config/nvim   # or: git clone
nvim
```

On the first start, Neovim installs the plugins at the versions pinned in `nvim-pack-lock.json`.
Mason then installs the language servers and tools listed in `lua/plugins/lsp.lua`.

## Requirements

- Neovim 0.12+, git
- Node.js (Mason uses it to install prettier and fish-lsp)
- A C compiler (to build tree-sitter parsers)
- `lazygit` (for `<space>gz`)
- Search: `rg` and `fd`. If `bgrep` / `bfd` are installed, the picker and `:grep` use them instead.
- Toolchains for the language servers that Mason does not install:
  - Rust: `rust-analyzer` (rustup)
  - Haskell: `haskell-language-server-wrapper` (ghcup)
  - OCaml: `ocamllsp` and `ocamlformat` (opam)
  - Python: `ruff`
  - Unison: `ucm` (start it in the project first; Neovim connects to it)
  - Scala: `metals` (Coursier: `cs install metals`), plus a JDK
  - Blood: `blood` ([installer](https://github.com/anomalyco/blood#get-started), `~/.blood/bin` on `PATH`)

## Languages

| Language | LSP | Format on save |
|---|---|---|
| Elixir | expert | `mix format` |
| Rust | rust-analyzer | rustfmt |
| Haskell | hls | hls (ormolu/fourmolu) |
| OCaml | ocamllsp | ocamlformat |
| Python | ty + ruff | ruff (imports, fixes, format) |
| Unison | ucm | ucm |
| Scala | metals | metals (scalafmt) |
| Blood | blood lsp | none yet |
| Fish | fish-lsp | fish_indent |
| Lua | lua_ls (+ lazydev) | stylua |
| Markdown | marksman | prettier |

`:FormatToggle` turns format on save off everywhere. `:FormatToggle!` turns it off for the
current buffer.

## Plugins

- **UI:** catppuccin (with Rex's colors), mini.nvim, which-key, todo-comments, trouble
- **Git:** gitsigns (with inline blame), diffview, vim-fugitive, lazygit (through snacks)
- **Editor:** snacks.nvim (picker, file explorer, terminal, notifications, dashboard),
  guess-indent, nvim-treesitter, treesitter-context
- **Completion:** blink.cmp, friendly-snippets
- **LSP and tools:** nvim-lspconfig, mason, mason-tool-installer, fidget, lazydev, conform

## Layout

```
init.lua              entry point; loads everything in order
lua/config/           options, keymaps, autocmds, plugin list (pack.lua)
lua/plugins/          setup for each plugin area
after/lsp/<name>.lua  per-server overrides (in after/ so they win over nvim-lspconfig)
nvim-pack-lock.json   pinned plugin versions
```

## Updating plugins

`:PackUpdate` (or `<space>pu`) shows the changes. `:w` applies them and `:q` cancels. Commit
`nvim-pack-lock.json` afterward. `:PackClean` removes plugins that are no longer in the config.
