# Vim key bindings

Custom mappings from `configs/vim/.vimrc` plus the plugin defaults worth knowing. Leader is `,`. Stock Vim keys are left out unless the config changes them.

## Linting and code (coc.nvim)

| Key | Mode | Action |
| --- | --- | --- |
| `]g` / `[g` | normal | Next / previous diagnostic, one-line message in the command line |
| `]e` / `[e` | normal | Next / previous error only |
| `gl` | normal | Full diagnostic message in a popup |
| `K` | normal | Hover docs |
| `gd` | normal | Go to definition |
| `gy` | normal | Go to type definition |
| `gi` | normal | Go to implementation |
| `gr` | normal | List references |
| `<leader>cn` | normal | Rename the symbol under the cursor across the project |
| `<leader>cf` | normal | Format the buffer (ruff, shfmt, clang-format via clangd) |
| `<leader>cf` | visual | Format the selection (`V<leader>cf` for one line, ruff and clangd only) |
| `<leader>ca` | normal | Code actions at the cursor, e.g., a ruff or shellcheck fix |
| `<leader>ca` | visual | Code actions for the selection |
| `<leader>cl` | normal | Code actions for the current line |
| `<leader>cq` | normal | Apply the preferred fix on the current line, no menu |
| `Ctrl-o` / `Ctrl-i` | normal | Jump back / forward (stock Vim) |
| `Ctrl-d` / `Ctrl-u` | normal, insert, visual | Scroll an open popup, otherwise smooth-scroll |
| `Tab` / `S-Tab` | insert | Next / previous completion item |
| `Enter` | insert | Accept completion |
| `Ctrl-Space` | insert | Open completion |

Saving a Python file formats it with ruff, applies ruff fixes, and sorts imports. Every save trims trailing whitespace and trailing blank lines.

Fortran is linted with `gfortran -fsyntax-only -Wall` as you type and formatted by fprettify on `<leader>cf`. Module `.mod` files go to `~/.cache/gfortran-lint`, so open a module's source once before files that `use` it lint cleanly. MPI include paths come from `mpifort -show`, so load the MPI module before starting vim. `gd` and `K` on MPI routines use the interface stub in `configs/vim/fortran-stubs/mpi.f90`, which is never linted or compiled. LaTeX gets texlab diagnostics as you type, chktex warnings on save, and latexindent formatting on `<leader>cf`.

| Command | Action |
| --- | --- |
| `:CocDiagnostics` | All diagnostics for the buffer in the location list (`:lnext` / `:lprev` step with "N of M") |
| `:CocList diagnostics` | Fuzzy list of diagnostics across open buffers |
| `:CocCommand workspace.undo` | Undo the last rename or other multi-file edit |

## Copilot

Copilot and these mappings are off on DCC and NCShare login nodes (hostname `dcc-login-*` or `login-*`).

| Key | Mode | Action |
| --- | --- | --- |
| `Ctrl-e` | insert | Accept suggestion |
| `Ctrl-l` | insert | Accept next word |
| `Ctrl-j` / `Ctrl-k` | insert | Next / previous suggestion |

## Search and files

| Key | Mode | Action |
| --- | --- | --- |
| `Space` / `Ctrl-Space` | normal | Search forward / backward |
| `<leader>Enter` | normal | Clear search highlight and close the preview window (e.g., a hunk preview) |
| `*` / `#` | visual | Search for the selection forward / backward |
| `<leader>r` | visual | Replace the selection (prefills `:%s`) |
| `Ctrl-f` | normal | fzf files |
| `<leader>f` | normal | ripgrep in the project |
| `<leader>*` | normal | ripgrep for the word under the cursor |
| `<leader>q` | normal | fzf command history |
| `-` | normal | Yazi file manager (inside Yazi's shell, quits Vim back to Yazi) |
| `<leader>nn` | normal | Toggle NERDTree at the current file |
| `<leader>nf` | normal | Reveal the current file in NERDTree |
| `<leader>nb` | normal | NERDTree from a bookmark |
| `F8` | normal | Toggle Tagbar |
| `<leader>cd` | normal | `cd` to the current file's directory |

## Git

| Key | Mode | Action |
| --- | --- | --- |
| `]h` / `[h` | normal | Next / previous hunk (gitgutter) |
| `<leader>d` | normal | Toggle gitgutter signs |
| `<leader>b` | normal | Blame the current line |

| Command | Action |
| --- | --- |
| `:Git` | fugitive status (stage with `s`, commit with `cc`) |
| `:DiffConflicts` | Two-way diff of a file with merge conflicts |
| `:GitTimeLapse` | Step through the file's history |

## Windows, buffers and tabs

| Key | Mode | Action |
| --- | --- | --- |
| `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | normal | Move to the window left / down / up / right |
| `Ctrl-w -` / `Ctrl-w \` | normal | New horizontal / vertical split |
| `Ctrl-w z` | normal, visual, insert | Maximize / restore the window |
| `<leader>bd` | normal | Close the buffer and its tab |
| `<leader>ba` | normal | Close all buffers |
| `<leader>tn` / `<leader>to` / `<leader>tc` | normal | New tab / close other tabs / close tab |
| `<leader>tm` | normal | Move tab (type the position) |
| `<leader>t<leader>` | normal | Next tab |
| `<leader>tl` | normal | Last used tab |
| `<leader>te` | normal | Edit a file in a new tab, starting in the current directory |

## Editing

| Key | Mode | Action |
| --- | --- | --- |
| `jk` | insert | Escape |
| `<leader>w` | normal | Save |
| `:W` | command | Save with sudo |
| `0` | normal | First non-blank character |
| `Alt-j` / `Alt-k` | normal, visual | Move the line or selection down / up |
| `<leader>y` / `<leader>Y` | normal, visual | Yank to the system clipboard |
| `<leader>p` / `<leader>P` | normal, visual | Paste from the system clipboard (visual keeps the unnamed register) |
| `p` / `P` | visual | Paste over the selection without overwriting the register (yankstack) |
| `Ctrl-p` / `Ctrl-n` | normal | After a paste, cycle to older / newer yanks (yankstack) |
| `i/` / `a/` | operator | Text between / including slashes, e.g., `ci/` in a path |
| `cs"'` / `ds"` / `ysiw"` | normal | Change / delete / add surrounding quotes (vim-surround) |
| `<leader>e` | normal | Open `.vimrc` (it reloads on save) |
| `<leader>ss` | normal | Toggle spell check |
| `<leader>sn` / `<leader>sp` | normal | Next / previous misspelling |
| `<leader>sa` / `<leader>s?` | normal | Add word to dictionary / suggest spellings |
| `mx` / `dmx` | normal | Set / delete mark `x`, shown in the sign column (vim-signature) |
| `m-` / `m<Space>` | normal | Delete marks on the line / in the buffer |

## Running code and the quickfix list

| Key | Mode | Action |
| --- | --- | --- |
| `F5` | normal, insert, visual | Run the file (Python, shell), or compile and run (C, C++, Go, Java) |
| `<leader>cc` | normal | Open the quickfix list |
| `<leader>n` | normal | Next quickfix entry |
| `Esc Esc` | terminal | Leave terminal mode, e.g., to scroll the IPython split |

## Python REPL (Python buffers)

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>S` / `<leader>s` | normal | Start IPython in a vertical / horizontal split |
| `<leader>h` | normal, visual | Send the line / selection to IPython |
| `<leader>r` / `<leader>R` | normal | `%run` the file / with timing |
| `<leader>l` | normal | Clear the IPython screen |
| `<leader>x` | normal | Close IPython |
| `<leader>qq` | normal | Restart IPython |

## Markdown and LaTeX

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>P` | normal (Markdown) | Paste an image from the clipboard |
| `<leader>t` | normal (TeX) | Table of contents |
| `<leader>v` | normal (TeX) | View the PDF in Skim |
| `\ll` | normal (TeX) | Start / stop continuous compilation (vimtex) |
| `\le` | normal (TeX) | Show compile errors |
| `\lc` | normal (TeX) | Clean auxiliary files |
| `<leader>ik` | normal (TeX) | Reformat the paragraph (also runs on save) |
| `is` / `as` | operator | Sentence text objects in Markdown and TeX |

`:MarkdownPreview` opens a live preview in the browser.

## Toggles

| Key | Action |
| --- | --- |
| `F3` | Line numbers, indent guides and gitgutter signs together (clean copy view) |
| `F9` | Line wrap |

## Command line

| Key | Action |
| --- | --- |
| `Ctrl-p` / `Ctrl-n` | Previous / next history entry matching the typed prefix |
| `$h` | Expands to `e ~/` |
| `$d` | Expands to `e ~/Desktop/` |
| `$j` | Expands to `e ./` |
| `$c` | Expands to `e` plus the current file's directory |
| `$q` | Delete back to the last `/` |
