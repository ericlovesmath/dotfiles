" Math-only regex syntax for markdown, layered on top of treesitter.
" Gives VimTeX conceal and vimtex#syntax#in_mathzone()

syntax include @tex syntax/tex.vim

syntax region mkdMath start=/\\\@<!\$/   end=/\$/   skip=/\\\$/ contains=@tex keepend
syntax region mkdMath start=/\\\@<!\$\$/ end=/\$\$/ skip=/\\\$/ contains=@tex keepend

" Override the longer look-back inherited from VimTeX
syntax sync minlines=64

let b:current_syntax = 'markdown_math'
