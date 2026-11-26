set t_Co=256
syntax on
set number

augroup TagsSemanticas
  autocmd!
  autocmd VimEnter,BufWinEnter * syntax match TagFluxo /\[FLUXO\].*/ containedin=ALL
  autocmd VimEnter,BufWinEnter * syntax match TagTransf /\[TRANSF\].*/ containedin=ALL
  autocmd VimEnter,BufWinEnter * syntax match TagErro /\[ERRO\].*/ containedin=ALL

  autocmd VimEnter,BufWinEnter * highlight TagFluxo ctermfg=39 guifg=#65accd cterm=bold
  autocmd VimEnter,BufWinEnter * highlight TagTransf ctermfg=46 guifg=#5ed39b cterm=bold
  autocmd VimEnter,BufWinEnter * highlight TagErro ctermfg=196 guifg=#C11E57 cterm=bold
augroup END
