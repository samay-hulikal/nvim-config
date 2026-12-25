# Samay's Neovim Configuration

A clean, plugin-centric Neovim setup for macOS and Linux, focused on LaTeX, Python and Rhino 8. It also holds configs for a few other tools.

**Contents:** [Install](#requirements) · [Structure](#structure) · [Plugins](#plugins) · [Customizations](#customizations) · [Keymaps](#keymaps) · [Snippets](#latex-snippets) · [Extending](#extending) · [Other tools](#other-tools) · [Troubleshooting](#troubleshooting)

## Requirements

- Neovim 0.12+
- `tree-sitter-cli`, a C compiler, `tar` and `curl` (parsers)
- `ripgrep` (live grep and TODO search)
- A Nerd Font (icons)
- MacTeX or TeX Live with `latexmk`; Skim (macOS) or Okular (Linux)
- Optional: Zotero with Better BibTeX (citations), Rhino 8 with `rhinocode` on your `PATH`

### macOS
```bash
brew install neovim tree-sitter-cli ripgrep
```

### Ubuntu
```bash
# Neovim (apt version is too old, use tarball)
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.bashrc
source ~/.bashrc

# Tree-sitter CLI (not from npm) and ripgrep
sudo apt install ripgrep
curl -LO https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz
gunzip tree-sitter-linux-x64.gz
sudo install tree-sitter-linux-x64 /usr/local/bin/tree-sitter
```

## Structure

```
~/.config/nvim/
├── init.lua                  # Bootstraps lazy.nvim, loads everything
├── lua/
│   ├── config/
│   │   ├── options.lua       # Editor settings
│   │   ├── keymaps.lua       # General keymaps
│   │   ├── filetypes.lua     # Indentation
│   │   ├── autocmds.lua      # Templates, highlighting, Obsidian links
│   │   ├── clipboard.lua     # Clipboard over SSH
│   │   ├── zcite.lua         # Zotero citations
│   │   ├── rhino.lua         # Rhino 8 integration
│   │   └── style.lua         # Copies the style folder into projects
│   ├── plugins/              # One file per plugin, loaded automatically
│   └── themes/               # kanagawa, rose-pine, tokyonight
├── after/ftplugin/python.lua # Rhino keymaps
├── rhino/wrapper.py          # Runs scripts inside Rhino, reports errors
├── luasnippets/tex.lua       # LaTeX snippets
├── templates/                # .tex templates, and style/ (colors, plot style)
├── spell/                    # Personal dictionary
└── aerospace/ yazi/          # Other tools
```

## Plugins

Managed by [lazy.nvim](https://github.com/folke/lazy.nvim).

| Plugin | Purpose |
|--------|---------|
| kanagawa (active), rose-pine, tokyonight | Colorschemes |
| nvim-tree | File explorer |
| telescope | Fuzzy finder |
| telescope-ui-select | Shows selection menus in Telescope |
| harpoon | Short list of files to jump between |
| flash | Jump anywhere on screen using labels |
| nvim-lspconfig, mason, mason-lspconfig | Language servers (Pyright) |
| nvim-cmp | Completion from LSP, snippets, omni, buffer and paths |
| LuaSnip | Snippets |
| nvim-treesitter | Syntax highlighting |
| vimtex | LaTeX editing and compilation |
| nvim-autopairs | Auto-close brackets and quotes |
| nvim-surround | Add, change or delete surrounding characters |
| gitsigns | Git changes in the gutter |
| todo-comments | Highlight and search TODO, FIX, WARN, NOTE; adds INTERESTING, FfT (food for thought) and S' TESTS |
| lualine | Statusline |
| mini.tabline | Buffers as tabs |
| indent-blankline | Indentation guides |
| plenary, nvim-web-devicons, cmp-* | Libraries, icons and completion sources used by the above |

## Customizations

- **Editor:** relative line numbers, system clipboard, US English spell check. Python indents by 4 spaces, everything else by 2.
- **SSH clipboard:** over SSH, yanks reach your local clipboard through OSC 52.
- **LaTeX templates:** opening a new `.tex` file offers a template from `templates/` and creates `refs.bib` beside it.
- **Project style:** `<leader>cs` copies `templates/style/` into the current folder as `style/`. Edit `colors.py` and `pretty_plots.mplstyle`; Python and LaTeX both read them.
  - Python: `import style`, then `style.apply()` and `style.maincolor`.
  - LaTeX: `\input{style/style.tex}` after `xcolor`, then `\textcolor{maincolor}{...}` and `\plotstyle{axes.labelsize}`. Its `red` and `blue` replace the standard ones.
- **Zotero citations (`zcite`):** search Zotero, insert `\zcite{}{key}` and add the entry to your `.bib`. Zotero must be running. Your document must define `\zcite`; the bundled template does.
- **Obsidian:** `:ObsidianLink [name]` links the compiled PDF into the vault; later compiles refresh the link. The name defaults to the folder's, and only that name is refreshed. The vault path is set in `autocmds.lua`.
- **Rhino 8:** autocomplete works in any folder. Scripts run in the open Rhino, with prints and errors shown in Neovim. Don't set `extraPaths` in `pyrightconfig.json`; it overrides the Rhino paths.
  - **Packages:** scripts run in Rhino's Python 3.9, not your `.venv`. Rhino installs packages listed at the top of the script you run, e.g. `# r: numpy==2.0.2, scipy==1.13.1` (the newest versions for 3.9). Use the same versions in `.venv`.
  - **Arrays:** pass floats to `Rhino.Geometry`, e.g. `rg.Point3d(*row.tolist())` with a float array. NumPy integers and `float32` fail.

## Keymaps

Leader is `<Space>`. VimTeX uses `\`.

### General

| Key | Action |
|-----|--------|
| `<C-d>` / `<C-u>` | Half page down / up, centered |
| `n` / `N` | Next / previous match, centered |
| `<C-l>` (insert) | Jump past a closing delimiter |
| `<leader>e` | Toggle file explorer |
| `<leader>cs` | Create a `style/` folder with my colors and plot style |

### Find

| Key | Action |
|-----|--------|
| `<leader>ff` | Files |
| `<leader>fg` | Text (live grep) |
| `<leader>fb` | Buffers |
| `<leader>fh` | Help |
| `<leader>ft` | TODOs |

### Harpoon

| Key | Action |
|-----|--------|
| `<leader>a` | Add file |
| `<leader>p` | Edit list |
| `<C-p>` | Search list |
| `<C-j>` `<C-k>` `<C-l>` `<C-;>` | Open file 1, 2, 3, 4 |
| `[h` / `]h` | Previous / next file |

### Flash

| Key | Action |
|-----|--------|
| `<leader>s` | Jump to typed text |
| `<leader>S` | Select a treesitter node |
| `r` (after an operator) | Act on a distant spot, e.g. `yr` |
| `R` (visual or after an operator) | Search, then select a node |
| `<C-s>` (while searching) | Toggle labels |
| `f` `F` `t` `T` | As in Vim, with highlights; press again to repeat |

### Completion and snippets (insert mode)

| Key | Action |
|-----|--------|
| `<Tab>` / `<S-Tab>` | Next / previous item |
| `<CR>` | Accept (the first item if none is selected) |
| `<C-Space>` | Open menu |
| `<C-e>` | Close menu |
| `<C-b>` / `<C-f>` | Scroll docs |
| `<C-j>` / `<C-k>` | Next / previous snippet field |

### Surround

| Key | Action |
|-----|--------|
| `ys{motion}{char}` | Add, e.g. `ysiw)` |
| `ds{char}` | Delete |
| `cs{old}{new}` | Change |
| `S{char}` (visual) | Surround selection |

### LSP

| Key | Action |
|-----|--------|
| `gd` | Go to definition |
| `gr` | References |
| `K` | Hover info |
| `<leader>rn` | Rename symbol |

### Rhino (Python files)

| Key | Action |
|-----|--------|
| `<leader>rr` | Save and run in Rhino; tracebacks go to `:copen` |
| `<leader>rc` | Create a `pyrightconfig.json` for Rhino's Python 3.9 |

### LaTeX

| Key | Action |
|-----|--------|
| `<leader>zz` | Cite from Zotero (or `:Zcite [query]`) |
| `<leader>zx` | Cite from the existing `.bib` |
| `\ll` | Start / stop continuous compiling |
| `\lv` | View PDF at cursor |
| `\le` | Show errors |
| `\lt` | Table of contents |
| `\lc` | Clean auxiliary files |

More VimTeX keys: `:help vimtex-default-mappings`.

## LaTeX Snippets

Type the trigger, then accept it from the completion menu.

| Trigger | Result |
|---------|--------|
| `mk`, `dm` | Inline, display math |
| `beg`, `begeq`, `begfig` | Environment, equation, figure |
| `eq.`, `fig.` | Equation, figure reference |
| `ff`, `sqrt`, `sum`, `intt` | Fraction, root, sum, integral |
| `rd`, `_` | Superscript, subscript |
| `lr0` | `\left( \right)` |
| `bar`, `hat`, `tld`, `dot`, `ddot` | Accents |
| `bm`/`mbf`, `mcal`, `mfrak`, `txt`, `ttt` | Bold, calligraphic, Fraktur, text, monospace |
| `@e`, `@sn`, `@cs`, `@tn`, `@pd` | `\exp`, `\sin`, `\cos`, `\tan`, `\partial` |
| `@a`, `@b`, `@G`, ... | Greek letters; full list in `luasnippets/tex.lua` |

## Extending

- **Plugin:** add `lua/plugins/name.lua` and restart:
  ```lua
  return { "author/plugin-name", opts = {} }
  ```
- **Theme:** change the `require` in `lua/plugins/colorscheme.lua`, e.g. `return require("themes.rose-pine")`. Add new themes to `lua/themes/`.
- **Language server:** in `lua/plugins/lsp.lua`, add it to `ensure_installed`, e.g. `"lua_ls"`. Browse servers with `:Mason`.
- **Treesitter:** add the parser in `lua/plugins/treesitter.lua` and the filetype in `lua/config/autocmds.lua`.
- **LaTeX template:** drop a `.tex` file into `templates/`.

## PDF Sync

- **macOS (Skim):** in Settings → Sync, set the command to `/opt/homebrew/bin/nvim` and the arguments to `--headless -c "VimtexInverseSearch %line '%file'"`.
- **Linux (Okular):** opens at the cursor's line. Neovim listens on `/tmp/nvim`; for inverse search, point Okular's editor command at it.

## Other Tools

Independent of Neovim. Link each folder into `~/.config`, e.g. `ln -s ~/.config/nvim/yazi ~/.config/yazi`.

| Folder | Tool | Notes |
|--------|------|-------|
| `yazi/` | File manager | Kanagawa theme, opens files in Neovim; `cr` copies the relative path |
| `aerospace/` | macOS tiling window manager | `Alt` + `hjkl` to focus, add `Shift` to move; `Alt` + a number or letter for workspaces |

## Troubleshooting

- **Plugins not loading:** run `:Lazy`, then `I` to install or `U` to update.
- **LSP not working:** check `:checkhealth vim.lsp` and `:Mason`.
- **Skim inverse search failing:** check its Sync settings, restart Neovim and Skim, then recompile. Rebooting sometimes helps.
- **"Rhino isn't open":** start Rhino 8, then run the script again.
