# dotfiles

This is a repository to keep my dotfiles and other system related scripts which are synced between different computing systems.
Settings for each local computer and remote cluster can be found in the /locations directory.

Local machines:

- mac

Remote clusters:

- whitehall (WVU Physics and Astronomy)
- thorny (Thorny Flat WVU High Performance Computing)
- bridges2 (Bridges2 - Pittsburgh Supercomputing Center)
- stampede3 (Stampede3 - Texas Advanced Computing Center)
- frontera (Frontera - Texas Advanced Computing Center)
- perlmutter (NERSC cluster)
- timewarp (Duke AIMS Lab cluster)
- dcc (Duke DCC cluster)
- ncshare (NCShare cluster)

I basically create symlinks of each of the files in the directories to the system root.

## tmux

`configs/tmux.conf` is a standalone config (needs tmux 3.6+ and a Nerd Font). Symlink it to `~/.config/tmux/tmux.conf`, clone [tpm](https://github.com/tmux-plugins/tpm) into `~/.config/tmux/plugins/tpm`, then press `prefix I` to install plugins. Key bindings are in `configs/tmux-KEYS.md`.

## vim

`configs/vim/.vimrc` is a standalone config managed by [vim-plug](https://github.com/junegunn/vim-plug). Symlink it to `~/.vimrc` and `configs/vim/coc-settings.json` to `~/.vim/coc-settings.json`, then start vim; plugins install on first launch. Update them with `:PlugUpdate`. Key bindings are in `configs/vim/KEYS.md`.

## matplotlib

`configs/matplotlib` is used as `MPLCONFIGDIR` and is on `PYTHONPATH` (for `my_plot.py`) in the shell rcs. Load the PRB style by its full path, `plt.style.use("~/dotfiles/configs/matplotlib/prb.mplstyle")`.

## ripgrep

`configs/ripgreprc` holds the shared ripgrep defaults (`--hidden`, `--smart-case`, `.git`/`node_modules` excluded). The shell rcs and `configs/vim/.vimrc` point `RIPGREP_CONFIG_PATH` at it, so change ripgrep flags there rather than in individual commands.

## Obsidian

`obsidian/make_pdf.py` converts Obsidian notes to PDF through Pandoc, using `obsidian/custom.latex` and the Lua filters in `obsidian/filters/`. Convert a note with,

```bash
python3 ~/dotfiles/obsidian/make_pdf.py "<vault dir>" "<note>.md"
```

`AGENTS.md` has the template design decisions and table formatting tips.

Disclaimer: _I am a computational physicist, not a computer scientist. These scripts may not look very professional or adhere to coding conventions. They may also contain bugs._

Most of these scripts were written based on ideas of smart people on forums and repositories around the internet. Unfortunately, I have not been able to keep track of every single one of them to give credit to the original creators so if you find something I forgot to acknowledge please let me know.
