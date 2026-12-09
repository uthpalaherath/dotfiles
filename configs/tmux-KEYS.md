# tmux key bindings

Bindings from `configs/tmux.conf` plus the plugin keys. The prefix is `Ctrl-b` or `Ctrl-a`, and `<prefix> x` below means press the prefix, then `x`. Copy mode uses vi keys. Stock tmux keys are left out unless the config changes them.

## Sessions

| Key | Action |
| --- | --- |
| `<prefix> Ctrl-c` | New session |
| `<prefix> Ctrl-f` | Switch to a session by name |
| `<prefix> Shift-Tab` | Last session |
| `<prefix> X` | Kill the session (asks first) |
| `<prefix> Ctrl-s` / `<prefix> Ctrl-r` | Save / restore all sessions (tmux-resurrect). Continuum also saves automatically and restores on start |

## Windows

| Key | Action |
| --- | --- |
| `<prefix> c` | New window in `$HOME` |
| `<prefix> Ctrl-h` / `<prefix> Ctrl-l` | Previous / next window (repeatable) |
| `<prefix> Tab` | Last window |
| `<prefix> 0` | Window 10 |
| `<prefix> Ctrl-Shift-h` / `<prefix> Ctrl-Shift-l` | Move the window left / right (repeatable) |
| `<prefix> Shift-Left` / `<prefix> Shift-Right` | Move the window left / right |

## Panes

| Key | Action |
| --- | --- |
| `<prefix> -` / `<prefix> \` | Split below / right in the current directory. On a zoomed pane, unzoom instead |
| `<prefix> "` / `<prefix> %` | Split below / right in the current directory |
| `<prefix> h` / `j` / `k` / `l` | Move to the pane left / down / up / right (repeatable) |
| `<prefix> H` / `J` / `K` / `L` | Resize the pane by 2 cells (repeatable) |
| `<prefix> >` / `<prefix> <` | Swap the pane with the next / previous |
| `Ctrl-l` | Clear the screen and the scrollback (no prefix). In Vim it only passes `Ctrl-l` through, so scrollback is kept |

## Copy and paste

| Key | Action |
| --- | --- |
| `<prefix> Enter` | Enter copy mode |
| `v` / `y` | Begin selection / copy and exit (copy mode) |
| `H` / `L` | Start / end of line (copy mode) |
| `Escape` | Exit copy mode |
| `<prefix> p` | Paste the latest buffer |
| `<prefix> P` | Choose a buffer to paste |
| `<prefix> b` | List buffers |
| `<prefix> y` | Send the latest buffer to the system clipboard |
| `<prefix> f` | Hint labels over job IDs, hashes and paths to copy one (tmux-fingers) |
| `<prefix> u` | fzf over every token on the screen (extrakto) |

## Popups

| Key | Action |
| --- | --- |
| `` <prefix> ` `` | Shell in the current directory |
| `<prefix> F` | Yazi |
| `<prefix> G` | lazygit |
| `<prefix> i` | IPython |
| `<prefix> T` | btop, or htop if btop is missing |
| `<prefix> Ctrl-g` | navi cheat sheets, pastes the chosen command |

## Config and misc

| Key | Action |
| --- | --- |
| `<prefix> r` | Reload the config |
| `<prefix> e` | Edit the config in a new window and reload on exit |
| `<prefix> m` | Toggle mouse mode |
| `Ctrl-q` | Send the prefix to a nested tmux, e.g., on a cluster (no prefix) |
| `<prefix> I` / `<prefix> U` | Install / update plugins (tpm) |
| `<prefix> Alt-u` | Remove plugins no longer in the config (tpm) |
