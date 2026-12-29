# AGENTS.md

Guidance for coding agents working in this repository. Human-facing setup notes are in `README.md`.

## Ground rules

- This repository is public on GitHub. Never commit credentials, tokens, private keys, or hostnames and usernames that aren't already here. `.pypirc` is gitignored for this reason.
- Do not stage or commit. The owner commits.
- Scripts hardcode `/Users/ukh/...` paths in places. Keep that unless asked to make something portable.
- When you add, change or remove a mapping in `configs/vim/.vimrc` or a binding in `configs/tmux.conf`, update `configs/vim/KEYS.md` or `configs/tmux-KEYS.md` to match.

## Layout

| Path | Contents |
| --- | --- |
| `configs/` | Shared config files, symlinked into `~` or `~/.config` |
| `locations/<host>/` | Per-machine files: `mac/.zshrc`, `dcc/.bashrc`, and Slurm job script templates for each cluster |
| `bin/` | Personal CLI tools (`git-ai-commit`, `update-osc52pty`), not Slurm-specific |
| `slurm/` | Slurm helpers and cheat sheets for DCC and NCShare, plus `gpu-report`. Tools that work on both clusters, e.g., `sq` and `sj`, go in `slurm/utilities/`, which is on `PATH` there |
| `setups/` | Build configs for DFT codes (FHI-aims, SIESTA, VASP, ABINIT) and tmux install scripts |
| `cleanup/` | Scripts that remove scratch output from DFT and DMFT runs |
| `obsidian/` | Obsidian Markdown-to-PDF and web-export tooling (see below) |
| `skills/` | Claude Code skills, symlinked into `~/.claude/skills/` |
| `templates/` | LaTeX templates and latexmkrc |

## Symlinks on the Mac

Editing the file in this repository changes the live config, so test changes before saving.

| Live path | Repository file |
| --- | --- |
| `~/.zshrc` | `locations/mac/.zshrc` |
| `~/.gitconfig`, `~/.inputrc` | `configs/` |
| `~/.vimrc`, `~/.gvimrc`, `~/.vim/coc-settings.json`, `~/.config/flake8` | `configs/vim/` |
| `~/.config/tmux/tmux.conf`, `~/.config/btop/btop.conf` | `configs/` |
| `~/.config/{lazygit,navi,yazi,tealdeer}/` | `configs/<tool>/` |
| `~/.claude/CLAUDE.md` | `configs/CLAUDE.md` (global agent instructions) |
| `~/.claude/skills/update-apps` | `skills/update-apps` |
| `~/.claude/skills/vim-tools` | `skills/vim-tools` |

`~/.ssh/config` is not managed here.

## Obsidian PDF workflow

`obsidian/make_pdf.py` converts Obsidian notes to PDF through Pandoc, using `obsidian/custom.latex` and the Lua filters in `obsidian/filters/` (adapted from zcysxy/obsidian-pandoc-filters). It is a general Markdown-to-PDF converter, not a manuscript generator. Run it on a note with,

```bash
python3 ~/dotfiles/obsidian/make_pdf.py "<vault dir>" "<note>.md"
```

The vault is at `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notebooks`.

### Key decisions

- Use the `article`-based template, not RevTeX. Don't reintroduce RevTeX unless asked for manuscript-style output.
- Bibliography goes through Pandoc `--natbib` plus BibTeX, with numeric citations via `\usepackage[numbers,sort&compress]{natbib}`. BibTeX is skipped when the `.aux` file has no `\citation` entries.
- Avoid document-specific post-processing. If one note renders badly, fix it in Markdown first.
- `make_pdf.py` runs `pandoc-crossref` with `cref=true`. Keep the metadata defaults `figPrefix=Fig.`, `tblPrefix=Table`, `eqnPrefix=Eq.`, `secPrefix=Sec.` so references render as `Fig. 1` and not pandoc-crossref's lowercase `fig. 1`.

### Template contents

Kept in `custom.latex`, with the reason:

- `hyperref` for PDF links. Don't confuse it with `xr-hyper`, which was for external LaTeX cross-references and was removed.
- `doi`, so BibTeX DOI fields become `https://doi.org/...` links.
- `tcolorbox`, because `filters/callout.lua` emits raw `tcolorbox` for Obsidian callouts.
- A gray `quote` environment override, so plain blockquotes render as gray boxes.
- `$for(header-includes)$ ... $endfor$`, because `filters/preamble.lua` injects algorithm, TikZ, theorem, and highlight support there.
- `bbm`, because `filters/math.lua` rewrites `\mathbb{1}` to `\mathbbm{1}`.
- `\setlength{\parindent}{0pt}` and `\setlength{\parskip}{0.5em}` for Markdown-like paragraph spacing.
- `\passthrough`, because Pandoc emits inline code as `\passthrough{\lstinline!...!}`.
- `\setlength{\LTcapwidth}{\textwidth}` so longtable captions use the full text width.

Removed, and should stay out: `\graphicspath`, `xr-hyper`, `sm.tex`/`sm.aux` helpers, `todonotes`, `\TODO`, `\uthpala`.

### Callouts

`> [!NOTE] Title` callouts go through `filters/callout.lua`, which matches types case-insensitively. Blockquotes without a `[!type]` marker use the gray `quote` override.

### Tables

Pandoc uses the dash counts in a pipe table's separator row as relative column widths for LaTeX `longtable`, and colons set alignment,

```markdown
| short | wider column |
| --- | ------------------------------ |
```

`|:---|` is left-aligned, `|---:|` right, and `|:---:|` centered.

For dense tables, such as Slurm nodelists, tune the separator row instead of adding Python post-processing. If inter-column padding is too wide, check `\tabcolsep` in `custom.latex`. Tables are `booktabs`-style on purpose, with minimal horizontal rules and no vertical borders.

## Other Obsidian tooling

`obsidian/obsidian_md_web_export.py` reformats notes for the Jekyll website and expects the `attachment-*` directory layout. `obsidian/snippets/` holds vault CSS snippets, and `obsidian/.obsidian.vimrc` is the Vimrc Support plugin config.
