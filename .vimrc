set termguicolors
syntax on
set number

augroup TagsSemanticas
  autocmd!
  " Fundo e texto base azulados frios
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight Normal guifg=#c8d6f0 guibg=#12121f
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight NonText guifg=#3b425c guibg=#12121f
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight EndOfBuffer guifg=#3b425c guibg=#12121f
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight LineNr guifg=#5c678a guibg=#12121f

  " Força todos os textos e pontuações do JS a usarem o branco-azulado frio (#c8d6f0)
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight link javaScriptBraces Normal
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight link javaScriptParens Normal
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight link javaScriptOperator Normal
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight link javaScriptMember Normal
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight link javaScriptFunction Normal
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight link Special Normal

  " Palavras-chave (const, let, var) no azul lavanda (#82aaff)
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight javaScriptIdentifier guifg=#82aaff gui=NONE
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight Identifier guifg=#82aaff gui=NONE
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight Type guifg=#82aaff gui=NONE

  " Força TODAS as strings do JS ('...', "...", `...`) a usarem o verde menta (#5ed39b)
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight String guifg=#5ed39b gui=NONE
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight javaScriptStringS guifg=#5ed39b gui=NONE
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight javaScriptStringD guifg=#5ed39b gui=NONE
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight javaScriptStringT guifg=#5ed39b gui=NONE

  " Números em rosa-malva dessaturado com fundo frio (#c4789c)
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight Number guifg=#c4789c gui=NONE
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight javaScriptNumber guifg=#c4789c gui=NONE

  " Tags semânticas
  autocmd VimEnter,BufWinEnter * syntax match TagFluxo /\[FLUXO\].*/ containedin=ALL
  autocmd VimEnter,BufWinEnter * syntax match TagTransf /\[TRANSF\].*/ containedin=ALL
  autocmd VimEnter,BufWinEnter * syntax match TagErro /\[ERRO\].*/ containedin=ALL

  autocmd ColorScheme,VimEnter,BufWinEnter * highlight TagFluxo guifg=#65accd gui=bold cterm=bold
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight TagTransf guifg=#5ed39b gui=bold cterm=bold
  autocmd ColorScheme,VimEnter,BufWinEnter * highlight TagErro guifg=#C11E57 gui=bold cterm=bold
augroup END

colorscheme habamax
