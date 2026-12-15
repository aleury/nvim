# Neovim cheat sheet

`<space>` is the leader key. Press it and **wait** to see every command (which-key).
`<space>sk` searches all keys by name. `<space>?` opens this sheet.

## Files and search   (snacks picker)

| Neovim | Does | Zed |
|---|---|---|
| `<space><space>` | Find file (ranks recent files higher) | `cmd-p` |
| `<space>/` or `g/` | Grep the project | `cmd-shift-f` / `g/` |
| `<space>sw` | Grep word under cursor (or selection) | |
| `<space>fr` | Recent files | |
| `<space>fb` | Open buffers (like open tabs) | `ctrl-tab` |
| `<space>sb` | Search lines in this file | `cmd-f` |
| `<space>sr` | Reopen the last search where you left it | |
| `<space>e` | File tree on the left | `cmd-shift-e` |
| `<space>fc` | Files in your Neovim config | |
| `<space>:` | Command history | |

**Inside a picker:** type to filter · `Enter` open · `ctrl-j/k` or `ctrl-n/p` move ·
`ctrl-v` open in vertical split · `ctrl-s` horizontal split · `Tab` select multiple ·
`ctrl-q` send to quickfix list · `alt-h` show hidden files · `alt-i` show ignored files ·
`alt-p` toggle preview · `ctrl-f/b` scroll preview · `Esc` close
Search syntax: `'exact` · `^start` · `end$` · `!exclude` · `a | b`

**Inside the file tree:** `l`/`Enter` open · `h` collapse · `Backspace` up one dir ·
`a` new file (end with `/` for a folder) · `r` rename · `d` delete · `c` copy · `m` move ·
`y` yank, `p` paste · `H` hidden · `I` ignored · `o` open in macOS · `Z` collapse all · `q` close

## Code   (LSP)

| Neovim | Same as Zed vim mode | Does |
|---|---|---|
| `gd` | `gd` | Go to definition |
| `gD` | `gD` | Go to declaration |
| `grt` | `gy` | Go to type definition |
| `gri` | `gI` | Implementations |
| `grr` | `gA` | References |
| `K` | `gh` | Hover docs (press again to enter the popup) |
| `<space>ca` / `gra` | `g.` | Code action (`cmd-.` in Zed) |
| `<space>cr` / `grn` | `cd` | Rename (`F2` in Zed) |
| `<space>ss` | `gs` | Symbols in this file (`cmd-shift-o` in Zed) |
| `<space>sS` | `gS` | Symbols in project (`cmd-t` in Zed) |
| `<space>cs` | | Symbols outline panel |
| `<space>cR` | | Rename file (updates imports, if the server supports it) |
| `<space>cf` | | Format now |
| `<space>cc` | | Run code lens |
| `]]` / `[[` | | Next/prev use of the word under the cursor |
| `ctrl-k` (insert) | | Signature help |
| `ctrl-o` / `ctrl-i` (or `Tab`) | `ctrl-o` / `ctrl-i` | Jump back / forward (after `gd`, works across files) |
| `ctrl-^` | | Switch to the last file you were in |

**Markdown** (marksman): `gd` on a link goes to its heading or file · link completion ·
`grn` on a heading renames it and updates the links · `gO` / `gs` list headings.
Prettier formats `.md` files on save.

## Diagnostics

| Neovim | Does |
|---|---|
| `]d` / `[d` | Next / prev diagnostic (same as Zed) |
| `<space>cd` | Show this line's full message |
| `<space>xx` | Panel: all diagnostics (`cmd-shift-m` in Zed) |
| `<space>xb` | Panel: this file only |
| `<space>sd` | Fuzzy search diagnostics |
| `<space>xt` / `<space>st` | TODO / FIXME comments (panel / picker) |

## Completion   (blink.cmp)

Pops up as you type. `ctrl-y` accept · `ctrl-n/p` or arrows move · `ctrl-e` dismiss ·
`ctrl-space` open manually or show docs · `ctrl-f/b` scroll docs · `Tab`/`Shift-Tab` jump through snippet fields ·
`ctrl-k` signature. Faint "ghost text" shows what `ctrl-y` would insert.

## Git   (gitsigns, diffview, fugitive, lazygit, snacks)

The author, date and message of the cursor's line show at the end of the line (like GitLens).

| Neovim | Does |
|---|---|
| `]c` / `[c` (also `]h` / `[h`) | Next / prev changed hunk (same as Zed) |
| `<space>gp` | Preview the hunk inline |
| `<space>gs` / `<space>gr` | Stage / reset hunk (works on a visual selection too) |
| `<space>gb` | Blame this line (popup with the full commit) |
| `<space>gA` | Blame the whole file. `Enter` on a line opens its commit, `q` closes |
| `<space>ub` | Toggle the inline blame |
| `<space>gd` | Diff this file |
| `<space>gv` | Diff view of all changes, side by side. `q` closes |
| `<space>gf` | History of this file (on a visual selection: history of those lines). `q` closes |
| `<space>gF` | History of the repo |
| `<space>gz` | Lazygit (`q` closes, `?` shows its keys) |
| `<space>gZ` | Lazygit log of this file |
| `<space>gg` | Changed files (git status) |
| `<space>gl` | Git log |
| `<space>gB` | Open this file on GitHub |
| `:Git …` | Any git command (fugitive), e.g. `:Git commit`, `:Git push` |

## Windows, buffers, terminal

| Neovim | Does |
|---|---|
| `ctrl-/` | Fish terminal on the right (toggle). `Esc Esc` returns to normal mode inside it |
| `ctrl-h/j/k/l` | Move between splits |
| `ctrl-w v` / `ctrl-w s` | Split vertical / horizontal (same as Zed) |
| `shift-h` / `shift-l` | Prev / next buffer |
| `<space>bd` / `<space>bo` | Close buffer / close all others |
| `ctrl-s` | Save |
| `q` | Closes help, quickfix and popup windows |

## Editing extras

| Neovim | Does |
|---|---|
| `gc{motion}` / `gcc` | Comment (built in) |
| `sa{motion}{char}` | Add surround, e.g. `saiw"` wraps the word in quotes |
| `sd{char}` / `sr{old}{new}` | Delete / replace surround, e.g. `sr"'` |
| `J` / `K` (visual) | Move selected lines down / up |
| `ia`/`aa`, `if`/`af`, `iq`, `ib` … | Extra text objects: argument, function call, quote, bracket |
| `za` / `zR` / `zM` | Toggle fold / open all / close all |
| `Q` (0.13+) | Add a cursor (multicursor). `zq{motion}` adds cursors at every match · `]C` next cursor · `ctrl-l` clear · `gQ` restore. Macros: use `@q` / `@@` |

## Toggles   (`<space>u…`)

`<space>uf` format on save · `<space>uh` inlay hints · `<space>ud` diagnostics ·
`<space>ul` diagnostics as text or as lines · `<space>uw` line wrap

## Commands

| Command | Does |
|---|---|
| `:PackUpdate` (`<space>pu`) | Update plugins: review the changes, `:w` to apply, `:q` to cancel |
| `:PackClean` | Remove plugins you deleted from the config |
| `:Mason` | Language servers and tools |
| `:FormatToggle` / `:FormatToggle!` | Format on save off/on (everywhere / this buffer) |
| `:checkhealth vim.lsp` (`<space>cl`) | Which language servers are attached, and why not |
| `:restart` | Restart Neovim to load config changes. On 0.13+ your open files come back |
| `:Tutor` | Neovim's built-in tutorial |

## Where things live

`~/.config/nvim/lua/config/` options, keymaps, autocmds, plugin list
`~/.config/nvim/lua/plugins/` setup for each plugin area
`~/.config/nvim/after/lsp/` per-server settings (in `after/` so they override nvim-lspconfig)
Unison: start `ucm` in the project first; Neovim connects to it. The fish function
`~/.config/fish/functions/ucm.fish` adds `--lsp-format`, so `.u` files format on save. ucm only
formats code that typechecks.
