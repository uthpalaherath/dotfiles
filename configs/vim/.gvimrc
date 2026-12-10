set transparency=0

" Default GUI font
set guifont=JetBrainsMono\ Nerd\ Font:h16

" Prepend conda base and ~/.local/bin so LSP servers and tools (fortls, ruff, ...) are found.
let $PATH = expand('~/.local/bin') . ':' . expand('~/miniforge3/bin') . ':' . $PATH

" coc.vim
let g:coc_node_path = get(glob('~/.nvm/versions/node/*/bin/node', 0, 1), -1, 'node')
