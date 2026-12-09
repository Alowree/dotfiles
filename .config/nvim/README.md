# My Neovim config

> Lean, pure-core Neovim setup with 16 plugins using native `vim.pack` (no plugin manager needed)

![Neovim](https://img.shields.io/badge/NeoVim-0.13+-57A143?style=flat-square&logo=neovim)
![Plugins](https://img.shields.io/badge/plugins-16-orange?style=flat-square)

- Uses native `vim.pack` (no lazy.nvim/packer overhead)
- Pure-core subset: plugin-backed namespaces stay in `~/.config/nvim-scratch`
- 16 LSP servers pre-configured and filtered to the binaries this machine has
- One formatter per project through conform.nvim, with the LSP as a fallback
- Per-directory sessions that save every 30 seconds and restore on entry
- Same keymap surface as `nvim-scratch`; shared keys keep the same mode, description and action

## Core Plugins

| Plugin                          | Purpose                                                       |
| ------------------------------- | ------------------------------------------------------------- |
| blink.cmp                       | Completion with LSP, path, buffer, snippets, fuzzy matching   |
| blink-cmp-words                 | WordNet dictionary completion for prose filetypes             |
| blink-cmp-dictionary (optional) | Dictionary source, disabled by default                        |
| blink-emoji.nvim                | Emoji completion in markdown and gitcommit                    |
| conform.nvim                    | Format on save, picking oxfmt, prettier, taplo or stylua      |
| fff.nvim                        | File finder and live grep picker                              |
| friendly-snippets               | Pre-built snippets consumed by blink.cmp                      |
| img-clip.nvim                   | Paste images from the clipboard into markdown                 |
| lualine.nvim                    | Statusline with git branch, diff, diagnostics and file info   |
| nvim-surround                   | Add, change and delete surrounding pairs                      |
| nvim-treesitter                 | Syntax highlighting, folding and indentation                  |
| nvim-treesitter-textobjects     | Function, class, parameter, comment, statement and loop moves |
| nvim-web-devicons               | Filetype icons                                                |
| oil.nvim                        | File explorer and editable directory listings                 |
| tokyonight.nvim                 | Colorscheme                                                   |
| which-key.nvim                  | Keybinding discovery and grouped prefixes                     |

## Minimal custom features (no plugins required)

| Feature       | File                     | Description                                                                               |
| ------------- | ------------------------ | ----------------------------------------------------------------------------------------- |
| Options       | `config/options.lua`     | Leader key, editor options, spellfile, custom filetypes and the native message layer      |
| Auto-pairs    | `config/pairs.lua`       | Context-aware bracket and quote pairs, treesitter-aware inside markdown fenced code       |
| Keymaps       | `config/keymaps.lua`     | Motions, windows, tabs, quickfix, terminal, toggles and file helpers                      |
| Buffers       | `config/buffer.lua`      | Buffer navigation and closing without breaking the window layout                          |
| Diagnostics   | `config/diagnostics.lua` | Diagnostic signs, virtual text, navigation and the diagnostic toggle                      |
| LSP utilities | `config/lsp.lua`         | Server setup, attach keymaps, call hierarchy, workspace diagnostics and inlay hints       |
| Multicursor   | `config/mcursor.lua`     | Column-align native multicursors and replay one motion at every cursor                    |
| Pack UI       | `config/pack.lua`        | Browser for the `vim.pack` plugin registry                                                |
| Picker        | `config/picker.lua`      | Floating list with live filter, preview, ranking and split/tab actions                    |
| Picker lists  | `config/lists.lua`       | Marks, jumps, registers, quickfix, commands, autocmds, history, undo and recent files     |
| File tree     | `config/tree.lua`        | Sidebar tree that reveals the current file, hides gitignored paths and folds with `h`/`l` |
| Session       | `config/session.lua`     | Per-directory auto-save and restore, plus `:Session save` and `:Session list`             |
| Writing       | `config/writing.lua`     | Prose abbreviations, address expansions and symbol shortcuts                              |
| UI overrides  | `config/ui2.lua`         | Native `ui2` message layer with a pager that fills the window                             |
| netrw         | `config/netrw.lua`       | Tree-style netrw defaults and `q` to close                                                |
| TypeScript    | `config/typescript.lua`  | The settings both TypeScript servers share so the two `lsp/` files cannot drift apart     |
| Autocmds      | `config/autocmds.lua`    | Last edit position, yank highlight, IME switching and close-with-`q`                      |
| Markdown      | `ftplugin/markdown.lua`  | Markdown buffer options, code-block text objects and blockquote toggle                    |
| Mail          | `ftplugin/mail.lua`      | Mail writing setup with prose abbreviations and paragraph wrapping                        |

## What the runtime already does

The config asks Neovim for what Neovim has, so the code stays small:

- Native LSP, diagnostics, multicursor and message UI replace plugin-backed versions.
- `vim.iter`, `vim.list_slice`, `vim.fs` and `nvim_set_hl` replace hand-rolled helpers.
- `ui2` is enabled with one change, a pager that fills the window. Every other `messagesopt` item and height is already the default.
- `config/lsp.lua` filters the server list, so a server that is not installed stays silent instead of failing once per buffer.
- `blink.cmp` loads on the first insert-mode or command-line entry, so a session that never types does not pay for it.
- The session layer writes the layout on exit, every 30 seconds, and when `:restart` is used.

## Installation

```bash
# Backup existing config
mv ~/.config/nvim ~/.config/nvim.bak

# Put this checkout in place
cp -r /path/to/this/nvim ~/.config/nvim

# Launch (plugins install automatically)
nvim
```

Prerequisites: Neovim 0.13+, Git, Ripgrep and a Nerd Font. Rust and Cargo are
needed to build blink.cmp's native module. Optional tools: `imagemagick` for
`img-clip`, plus the formatters conform.nvim picks up (`stylua`, `oxfmt`,
`prettier`, `taplo`, `goimports`/`gofmt`, `ruff`/`isort`/`black`).

On Linux the IME switch uses `fcitx5-remote`; on macOS it uses
`InputSourceSelector`; on Windows it uses the bundled `z-bin/im-select.exe`.

Update plugins: `<leader>pu` or `:lua vim.pack.update()`

## Development

Format the Lua files and confirm the config loads:

```bash
stylua lua ftplugin lsp
nvim --headless -u init.lua +qa  # load the config and report errors
```

## Quick Start

Leader key: `Space`

### Essential keybindings

```
Motions
  gh                First non-blank of the line
  gl                End of the line
  <leader>va        Select the whole buffer
  <A-j> / <A-k>     Move line or selection down/up (normal, insert, visual)
  j / k             Screen-line down/up without a count
  <Down> / <Up>     Same
  n / N             Search result, keep direction, centre
  * / #             Search word, stay in place
  <Esc>             Clear search highlight
  <C-s>             Save file

Files & Search
  <leader>ff        Find files (fff.nvim)
  <leader>fg        Live grep (fff.nvim)
  <leader>fw        Grep word/selection (fff.nvim)
  <leader>fc        Find config file (fff.nvim)
  <leader>fr        Recent files
  <leader>fR        Resume last fff search
  <leader><space>   Smart find files (fff.nvim)
  <leader>/         Grep (fff.nvim)
  <leader>E         File explorer (oil.nvim)
  -                 Open parent directory (oil.nvim)
  <leader>e         File explorer tree, reveals the current file
  <leader>fo        Open file in system app
  <leader>.         New buffer
  <leader>ow        Open weekly report
  <leader>N         Neovim news (:help news)
  <leader>W         Write buffer
  <leader>yy        Yank whole file
  <leader>fCf       Copy full file path
  <leader>fCn       Copy file name
  <leader>fCr       Copy relative file path
  <leader>?         Buffer keymaps (which-key)

Buffers
  <leader>fb        Buffers (picker)
  <leader>bb        Switch to other buffer
  <leader>bn/bp     Next/Previous buffer
  <leader>bd/bD     Delete buffer / force delete
  <leader>bo        Delete other buffers
  <leader>bl/br     Close all left/right buffers
  <leader>ba        Close all buffers
  <Tab>/<S-Tab>     Next/Previous buffer
  <S-h>/<S-l>       Previous/Next buffer
  [b / ]b           Previous/Next buffer

Lists (picker)
  <leader>sm        Marks (Enter jumps to the mark)
  <leader>sj        Jumps
  <leader>s"        Registers (Enter pastes, <C-y> yanks)
  <leader>s;        Change list
  <leader>sN        Messages
  <leader>sM        Man pages
  <leader>sq        Quickfix
  <leader>sl        Location list
  <leader>sC        Commands (Enter fills in the command)
  <leader>sa        Autocmds (Enter opens the source)
  <leader>:         Command history
  <leader>sc        Command history (alias)
  <leader>s/        Search history
  <leader>U         Undo states (Enter goes back to one)

Windows
  Ctrl-h/j/k/l      Navigate windows/panes
  <C-l>             Clear multicursors, else navigate right
  <C-Up/Down/Left/Right>    Resize window by 2
  <C-S-Up/Down/Left/Right>  Resize window by 5
  <leader>ww        Other window
  <leader>wd        Delete window
  <leader>w-        Split window below
  <leader>|         Split window right
  <leader>sv        Split window right
  <leader>sh        Split window below
  <leader>w=        Equalize window sizes
  <leader>wH        Move window far left
  <leader>wJ        Move window to bottom
  <leader>wK        Move window to top
  <leader>wL        Move window far right
  <C-w><space>      Window hydra mode (which-key)
  <leader>qq/qa     Quit all
  <leader>qw        Quit window

Tabs
  <leader><tab><tab>  New tab
  <leader><tab>]      Next tab
  <leader><tab>[      Previous tab
  <leader><tab>d      Close tab
  <leader><tab>o      Close other tabs
  <leader><tab>f      First tab
  <leader><tab>l      Last tab
  <leader><tab>n      New tab with current buffer
  <leader><tab>m      Move tab

LSP (native)
  gd                Goto definition
  gD                Goto declaration
  gR                References
  gI                Goto implementation
  gy                Goto type definition
  grt/grr/gri       Type definition / references / implementation
  gO / <leader>ss   Document symbols
  <leader>sS        Workspace symbols
  K / <leader>k     Hover documentation
  <leader>K         Keywordprg on the word (man, :help for vim)
  <leader>ca / gra  Code actions, fixes first. In visual mode, for the selection
  <leader>cl        Fix all (LSP)
  <leader>cf        Format buffer (conform.nvim, else the LSP)
  <leader>cF        Which formatter conform picks and why
  <leader>cJ        Format injected languages
  <leader>cr        Rename
  <leader>cR        Restart the LSP servers on this buffer
  <leader>cI/cO     Incoming/Outgoing calls
  <leader>cw        Workspace diagnostics

Diagnostics
  <leader>cd        Line diagnostics
  <leader>sd        Document diagnostics (picker, filterable)
  <leader>cD        Workspace diagnostics (picker, filterable)
  <leader>ud        Toggle diagnostics
  ]d / [d           Next/Prev diagnostic
  ]e / [e           Next/Prev error
  ]w / [w           Next/Prev warning
  ]D / [D           First/Last diagnostic

Quickfix / Location
  <leader>xq        Quickfix list
  <leader>xl        Location list
  [q / ]q           Previous/Next quickfix
  <leader>cn/cp     Next/Previous quickfix
  <leader>co/cc     Open/Close quickfix
  <leader>ln/lp     Next/Previous location
  <leader>lo/lc     Open/Close location

Formatting
  <leader>cf        Format buffer
  <leader>cF        Conform info
  <leader>cJ        Format injected languages
  <leader>uf        Toggle autoformat

Editing / motions
  gc / gcc          Toggle comment
  gx                Open path/URI with system handler
  ys / ds / cs      Add / delete / change surrounding (nvim-surround)
  S / gS / yS       Visual/normal surround variants
  af / if / ac / ic Treesitter function/class text objects
  aa / ia / ad / as Parameter/comment/statement text objects
  ]m / [m, ]] / [[  Next/previous function/class
  ]o / [o, ]M / [M  Next/previous loop/function
  ]n / [n, ]N / [N  Select next/previous node
  an / in           Select parent/child node
  <M-a>             Insert file path as comment
  dm                Delete mark
  z0                Fix spelling under cursor
  ]s / [s           Next/previous spelling error
  < / >             Indent and keep selection

Terminal
  <leader>fT / <C-:>  Terminal in cwd
  <Esc><Esc>          Leave terminal mode
  <C-/> / <C-_>       Hide terminal
  <C-h/j/k/l>         Navigate out of terminal
  <C-w>               Window prefix from terminal

UI toggles
  <leader>uw        Toggle wrap
  <leader>ul        Toggle line numbers
  <leader>uL        Toggle relative numbers
  <leader>uc        Toggle conceal level
  <leader>uA        Toggle tabline
  <leader>us        Toggle spell
  <leader>uh        Toggle inlay hints
  <leader>ud        Toggle diagnostics
  <leader>uf        Toggle autoformat
  <leader>ui        Inspect position
  <leader>uI        Inspect treesitter tree
  <leader>ur        Redraw / clear highlight
  <leader>un        Clear messages
  <leader>R         Restart Neovim

Multicursor / images
  <leader>M-        Replay next motion at every cursor
  <leader>Mc        Clear all cursors
  g<Space>          Align cursors into a column
  <leader>ip        Paste image from clipboard

Markdown
  am / im           Select around / inside a markdown code block
  <leader>mb        Toggle blockquote (paragraph or selection)

Sessions
  <leader>qs        Restore the session for this directory
  <leader>qr        Delete the session for this directory
  :Session [dir]    Restore a directory's session, the current one by default
  :Session save     Write the layout now
  :Session list     Pick a session, <C-d> deletes one

Pack (vim.pack)
  <leader>pp        Pack UI
  <leader>pu        Pack update all
  <leader>pd        Pack delete plugin
```

In pickers that list paths, `<C-v>`, `<C-s>` and `<C-t>` open the row in a
vertical split, horizontal split or new tab. `<Tab>` completes the filter from
the rows that are left, and `<Esc>` clears the filter before it closes.

## Shared keymap contract with `nvim-scratch`

Every key that exists in both configs has the same mode, description, and action.
`nvim` is the pure-core subset; these namespaces remain scratch-only feature
exceptions and are reserved in which-key:

| Namespace / key                                             | Owner                     |
| ----------------------------------------------------------- | ------------------------- |
| `<leader>d*`                                                | DAP debugger              |
| `<leader>g*`                                                | Git, gitsigns, VDiff      |
| `<leader>t*`                                                | Test/check runner         |
| `<leader>sr`                                                | grug-far search & replace |
| `<leader>mo`, `<leader>um`                                  | Markdown renderer         |
| `<leader>ue`                                                | Secret cloak              |
| `<leader>y` (Yank History), `y`, `p`, `P`, `<C-n>`, `<C-p>` | Yanky history             |
| `s`, `f`, `t` (normal)                                      | Custom jump motions       |
| `J`, `K` (visual)                                           | Move selection            |

## Notes

- `<A-a>` and `<M-a>` are the same key, so select-all is only `<leader>va`.
- `<C-l>` clears an active multicursor session first, then navigates right.
- `q` closes help, quickfix, oil, terminal and other scratch buffers through
  `close_with_q`; the tree and pack UI define it locally too.
- `nvim-tduyng` is the canonical keymap reference; `nvim-scratch` is the richer
  fork that includes the plugin-backed namespaces above.

---

## License

MIT
