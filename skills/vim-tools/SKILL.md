---
name: vim-tools
description: Install and update the external linters, formatters and language servers that vim/coc.nvim uses (ruff, fortls, fprettify, shellcheck, shfmt, clangd, texlab, chktex, latexindent, node, coc extensions) on DCC, NCShare or the Mac. Use when asked to set up, install, update or check vim's linting, fixing or LSP tools.
disable-model-invocation: true
---

# Install and update vim's lint, format and LSP tools

Arguments: an optional target (`dcc`, `ncshare`, `mac`), tool names, and/or `check` for a report only, e.g., `/vim-tools ncshare clangd texlab`. With no tools named, install every missing tool below and update every outdated one. With no target named, use the machine this is running on.

For the Mac, read "On the Mac" first. It replaces the paths, install methods and shadowing rules below, which are for the clusters. Vim itself belongs to `/update-apps` on the clusters and Homebrew on the Mac, and vim plugins to `:PlugUpdate`.

The list of tools comes from the coc.nvim comment block in `~/dotfiles/configs/vim/.vimrc` and from `~/dotfiles/configs/vim/coc-settings.json`. Read both first. If they name a tool that isn't in the table below, or no longer use one that is, say so.

## Where to run

- On a compute node of the target cluster (check `hostname`): run commands directly.
- Target `mac`: run commands directly on the Mac. It can't be reached from a cluster, so say so and stop there.
- Cluster target from a login node (`*login*`), the Mac, or a different cluster: run each command through `ssh dcc-agent '<cmd>'` or `ssh ncshare-agent '<cmd>'`. Never run anything on a login node.
- If the alias is missing (as on DCC, where `~/.ssh/config` has no agent aliases), say the target is unreachable from here and stop.

## Paths (clusters)

`BIN=~/.local/bin` on both clusters. `APPS=/hpc/group/rescomp/ukh/apps` on DCC and `APPS=~/apps` on NCShare. Same convention as `/update-apps`: single binaries are plain files in `$BIN`, and anything with more than a binary goes in `$APPS/<tool>-X.Y.Z/` with a `$BIN` symlink. No `.bashrc` edits are needed.

## Tools (clusters)

| Tool | Used for | Version cmd | Source and method |
|---|---|---|---|
| ruff | Python lint, format | `--version` | `uv tool install ruff` |
| fortls | Fortran server | `--version` | `uv tool install fortls` |
| fprettify | Fortran format | `--version` | `uv tool install fprettify` |
| shellcheck | shell lint | `--version` | koalaman/shellcheck, `shellcheck-v*.linux.x86_64.tar.xz`, plain file |
| shfmt | shell format | `--version` | mvdan/sh, raw asset `shfmt_v*_linux_amd64`, plain file |
| texlab | LaTeX server | `--version` | latex-lsp/texlab, `texlab-x86_64-linux.tar.gz`, plain file |
| latexindent | LaTeX format | `--version` | cmhughes/latexindent.pl, raw asset `latexindent-linux` saved as `latexindent`, plain file. Self-contained, no Perl modules needed |
| clangd | C/C++ server, lint, format | `--version` | clangd/clangd, `clangd-linux-X.Y.Z.zip`. The extracted `clangd_X.Y.Z/` becomes `$APPS/clangd-X.Y.Z/`, link `bin/clangd`. It needs its `lib/clang` headers, so never copy only the binary |
| chktex | LaTeX lint | `--version` | no Linux binary upstream, so use a conda env, see below |
| gfortran | Fortran lint | `--version` | system compiler. Only check that it's there, and report if not |
| node | runs coc.nvim | `--version` | nvm, see below |
| coc extensions | clangd, pyright, markdownlint, sh, diagnostic, json, texlab | see below | through vim, see below |

`latexmk` and a TeX distribution are out of scope. The vimrc turns off vimtex compilation when `latexmk` is missing.

## Procedure (clusters)

1. Resolve every tool in a clean login shell, because an inherited PATH can be stale: `env -i HOME=$HOME USER=$USER TERM=xterm bash -lic 'type -a -P TOOL'`. `-a` matters, since the first hit is what vim runs and later hits show shadowing.
2. Get the latest versions from `https://api.github.com/repos/<repo>/releases/latest` (`.tag_name`), `https://pypi.org/pypi/<pkg>/json` (`.info.version`), and `https://registry.npmjs.org/<ext>/latest` (`.version`). Query them in parallel.
3. Show one compact table: tool, path, installed, latest, action (install, update, none, shadowed). Stop here for `check`. Otherwise go ahead with the missing and outdated ones.
4. Download into a fresh `mktemp -d` dir. Run the new binary from there before installing it, which catches glibc mismatches.
5. Install plain files atomically: `install -m755 new $BIN/tool.new && mv -f $BIN/tool.new $BIN/tool`. For `$APPS` tools, put the new version in a new sibling dir, check that it runs from there, then `ln -sfn` the link. Chain dependent steps with `&&` and don't rely on `set -e`.
6. For the uv tools, run `uv tool install <pkg>` when missing and `uv tool upgrade <pkg>` when outdated. If a uv tool stops starting after a base Python upgrade, use `uv tool install --reinstall <pkg>`.
7. Fix shadowing (next section), then verify (last section).
8. After verifying, remove without asking the superseded `$APPS/<tool>-X.Y.Z/` dir and the scratch dirs. First list the old dir and check that no `$BIN` symlink points into it. If it holds anything that didn't come from the release, keep it and ask. Use literal full paths with `rm -r`, never variables or globs. If a safety check denies the removal, give the user the command instead.

Don't stage or commit anything.

## Shadowing by base conda (clusters)

`.bashrc` activates miniforge `base` after adding `$BIN` to PATH, so a copy in base wins over the one in `$BIN` and updates to `$BIN` have no effect. Don't reorder PATH, because that would change which `python3` and other tools win.

Once the `$BIN` copy runs, remove the base copy without asking. The user approved this on 2026-12-29 for the tools in the table above. Run the conda removal with `--dry-run` first. Stop and ask if it would remove anything beyond the named packages and dependencies nothing else uses. Conda can't see pip-installed packages, so also check their requirements with `importlib.metadata`. Requirements behind an `extra` marker don't count.

- conda packages: `mamba remove -y -n base <pkgs>`
- pip packages (channel `pypi` in `mamba list`): `<miniforge>/bin/python3 -m pip uninstall -y <pkg>`

Then check that `<miniforge>/bin` and `site-packages/<pkg>` no longer have the tool (fortls 1.12.0 files that conda didn't own were left behind on DCC), and report what was removed.

Found and removed on DCC 2026-12-29: ruff, fortls, texlab and chktex in base from conda, and fprettify from pip. That fortls was also broken: the package metadata said 3.2.2 but the code that ran was 1.12.0. So trust `fortls --version`, not `mamba list`.

## chktex (clusters)

Use a dedicated env, never base:

```
<miniforge>/bin/mamba create -y -p $APPS/chktex-X.Y.Z -c conda-forge --override-channels chktex=X.Y.Z
ln -sfn $APPS/chktex-X.Y.Z/bin/chktex $BIN/chktex
```

Take the latest version from `mamba search -c conda-forge --override-channels chktex`. The env is about 120 MB. The link works without activating it.

## node

The vimrc asks for node >= 20.19. `.bashrc` puts the highest version under `~/.nvm/versions/node/` on PATH. If node is missing or too old, `. ~/.nvm/nvm.sh && nvm install --lts`. If it meets the minimum, leave it alone and just mention a newer LTS, because global npm packages don't carry over to a new version. Don't remove old node versions without asking.

## On the Mac

Apple Silicon, zsh, Homebrew in `/opt/homebrew`. The node, coc extensions and Verify sections apply here too, with the differences noted below.

| Tool | Method |
|---|---|
| ruff, fortls, fprettify | `uv tool install <pkg>`, `uv tool upgrade <pkg>` |
| shellcheck, shfmt, texlab, latexindent | `brew install <pkg>`, `brew upgrade <pkg>` |
| clangd | Apple's `/usr/bin/clangd` from the Command Line Tools, updated by macOS Software Update. Report only. Don't install Homebrew `llvm` for it |
| chktex | TeX Live, `/Library/TeX/texbin/chktex`. Homebrew has no formula. Report only, because `tlmgr` needs sudo and TeX Live releases are upgraded by hand |
| gfortran | Homebrew `gcc`. Report only, because the science codes under `~/apps` may be linked against its libraries |
| node | nvm |

1. Resolve every tool in a clean login shell: `env -i HOME=$HOME USER=$USER TERM=xterm zsh -lic 'whence -ap TOOL'`. Ignore the `can't change option: zle` warnings.
2. Get the latest versions. Run `brew update`, then `brew outdated --json=v2 <pkgs>` for the Homebrew tools. Use PyPI and npm for the rest, as in the cluster procedure.
3. Show the same table, and stop here for `check`.
4. Run `brew upgrade --dry-run <pkgs>` before the real one. Always name the packages, since a bare `brew upgrade` upgrades everything. Stop and ask if it would also upgrade `gcc`, `macvim` or anything unrelated. Don't pin `macvim`: it links to versioned ruby, python and lua libraries, so a pin blocks the rebuild it needs when one of those is upgraded, and it stops launching.
5. Verify as in the last section, in the clean zsh shell. Homebrew removes its own old versions, so there's nothing to clean up except the scratch dir.

Shadowing: `~/.local/bin` comes before miniforge, which comes before `/opt/homebrew/bin`, and TeX Live is last. So a uv tool wins over a copy in base, but a copy in base wins over Homebrew. TeX Live's older `latexindent` behind the Homebrew one is expected. Leave it alone.

fortls (pip) and fprettify (conda) were removed from miniforge `base` on 2026-12-29, after the uv copies were in place. If a tool from the table turns up in base again, install it with uv, check that the uv copy wins, then ask before removing the base copy. The approval in the cluster shadowing section doesn't cover the Mac.

The shell sets `PYTHONDONTWRITEBYTECODE=1`, so fprettify prints its `SyntaxWarning` on every run unless it is installed with compiled bytecode: `uv tool install --reinstall --compile-bytecode fprettify`. Do this again after an upgrade if the warning comes back.

For coc extensions, BSD `script` takes the command as plain arguments and has no `-c`:

```
timeout 120 script -q /dev/null vim -i NONE -c 'CocUpdateSync' -c 'qa!' </dev/null
```

## coc extensions

Vim installs missing extensions from `g:coc_global_extensions` by itself on startup. To do it without a UI, vim needs a pty (this is the Linux form, see "On the Mac" for the other one). Don't use `vim -es`, which skips the vimrc and exits 1 without updating anything.

```
timeout 120 script -qec "vim -i NONE -c 'CocUpdateSync' -c 'qa!'" /dev/null </dev/null
```

For a missing extension, use `-c 'CocInstall -sync <ext>'` in place of `CocUpdateSync`. Compare versions before and after, since the exit code alone doesn't prove an update. On DCC vim exited 0 while its node process was still swapping in coc-pyright (5000+ small files, minutes on NFS). An unfinished swap shows up as `node_modules/.coc-download-*` dirs. Wait for them to disappear in a background command. Don't kill node or start a second install meanwhile:

```
for e in ~/.config/coc/extensions/node_modules/coc-*; do echo "${e##*/} $(jq -r .version $e/package.json)"; done
```

Don't run `:CocCommand clangd.install`. It puts a second clangd under the coc data dir.

Running vim sessions keep the old servers until `:CocRestart`, so remind the user.

## Verify

In a clean login shell, check that each tool resolves to the expected path first (`$BIN` on the clusters) and prints the expected version. Then run each one on a small file in the scratch dir, because a version string doesn't show that it works:

- `ruff check` on a file with an unused import reports F401.
- `printf 'program a\nx=1\nend program\n' | fprettify --silent -` indents the body and prints `x = 1`. A `SyntaxWarning` on the first run is harmless.
- `gfortran -fsyntax-only` on a file with a type error reports it.
- `shellcheck` on `echo $x` reports SC2086 (add a shebang), and `shfmt` reprints the file.
- `clangd --check=t.c` on `int main(){ return x; }` ends with `All checks completed, 1 errors`.
- `chktex -q` on a `.tex` file with `"bad"` quotes gives Warning 18. It exits nonzero when it finds warnings.
- `latexindent -l=$HOME/dotfiles/configs/latexindent.yaml a.tex` indents an `itemize` body.
- `texlab --version` and `fortls --version` are enough for those two.

Report what was installed, updated, left alone or failed, in a few lines.

## Status

- DCC (RHEL 9): installed 2026-12-29 with clangd 23.1.0, texlab 5.26.0, latexindent 4.0.3, chktex 1.7.10, fortls 3.2.2, fprettify 0.3.7.
- NCShare (Ubuntu 24.04): installed 2026-12-29 with the same versions as DCC. `gfortran` 13.3.0 is the system one and node 22.15.0 comes from nvm. Nothing was shadowed by base.
- Mac (arm64): first run 2026-12-29. Updated ruff to 0.17.8 and coc-pyright to 1.1.414, and moved fortls 3.2.2 and fprettify 0.3.7 from base to uv. All the Verify checks passed.
