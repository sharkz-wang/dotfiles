
" Make it more handy when accidentally fired vim
nnoremap <C-s> :w<cr>
nnoremap <C-q> :q<cr>

" Set GVim font
if has('gui_running')
	set guifont=Consolas\ 16
endif

" Enable clipboard sharing on Windows, GVim, and Linux terminal (tmux / OSC 52)
if has('clipboard') && (has('win32') || has('win64') || has('gui_running'))
	if has('unnamedplus')
		set clipboard=unnamed,unnamedplus
	else
		set clipboard=unnamed
	endif
elseif has('unix') && !has('gui_running') && exists('##TextYankPost')
	function! s:Osc52Yank(event) abort
		if a:event.operator !=# 'y'
			return
		endif
		let l:text = join(a:event.regcontents, "\n")
		if !empty($TMUX) && executable('tmux')
			call system('tmux load-buffer -w -', l:text)
			if v:shell_error == 0
				return
			endif
		endif
		if !executable('base64')
			return
		endif
		let l:b64 = substitute(system('base64', l:text), '[\r\n]', '', 'g')
		if v:shell_error != 0
			return
		endif
		if !empty($TMUX)
			let l:osc = "\ePtmux;\e\e]52;c;" . l:b64 . "\x07\e\\"
		else
			let l:osc = "\e]52;c;" . l:b64 . "\x07"
		endif
		if exists('*echoraw')
			call echoraw(l:osc)
		elseif filewritable('/dev/tty')
			call writefile([l:osc], '/dev/tty', 'b')
		endif
	endfunction

	augroup osc52_clipboard
		autocmd!
		autocmd TextYankPost * call s:Osc52Yank(v:event)
	augroup END
endif

" Fetch vundle repo into vim runtime dir if it hasn't been installed yet
let s:is_win = has('win32') || has('win64')
let s:home_dir = expand('~')
let s:vim_dir = s:home_dir . (s:is_win ? '/vimfiles' : '/.vim')
let s:bundle_dir = s:vim_dir . '/bundle'
let s:vundle_dir = s:bundle_dir . '/vundle'
let s:vundle_autoload = s:vundle_dir . '/autoload/vundle.vim'

let first_time_install = 0
if !filereadable(s:vundle_autoload)
	echo "Installing Vundle..\n"
	if !isdirectory(s:bundle_dir)
		call mkdir(s:bundle_dir, 'p')
	endif
	call system('git clone https://github.com/gmarik/vundle ' . shellescape(s:vundle_dir))
	if filereadable(s:vundle_autoload)
		let first_time_install = 1
	endif
endif
" End installing vundle

" Configurations for vundle
set nocompatible              " be improved
filetype off                  " required!

if filereadable(s:vundle_autoload)
	execute 'set rtp+=' . fnameescape(s:vundle_dir)
	call vundle#begin(s:bundle_dir)

	" Start loading bundles
	" let Vundle manage Vundle
	" required!
	Plugin 'gmarik/vundle'

	Plugin 'Lokaltog/vim-easymotion'
	Plugin 'kshenoy/vim-signature'
	Plugin 'nathanaelkane/vim-indent-guides'

	Plugin 'scrooloose/nerdtree'
	Plugin 'jistr/vim-nerdtree-tabs'
	Plugin 'viewdoc'

	Plugin 'wolfpython/cscope_map.vim'
	Plugin 'taglist.vim'
	Plugin 'a.vim'

	Plugin 'c9s/gsession.vim'

	Plugin 'ag.vim'
	Plugin 'ctrlp.vim'

	Plugin 'SingleCompile'

	Plugin 'tpope/vim-surround'
	Plugin 'scrooloose/nerdcommenter'
	Plugin 'michaeljsmith/vim-indent-object'

	Plugin 'tpope/vim-fugitive'

	Plugin 'preservim/vim-markdown'

	"Plugin 'Valloric/YouCompleteMe'
	Plugin 'Shougo/neocomplete.vim'
	Plugin 'Shougo/neosnippet'
	Plugin 'Rip-Rip/clang_complete'

	"Plugin 'SirVer/ultisnips'
	Plugin 'honza/vim-snippets'

	Plugin 'ap/vim-css-color'

	Plugin 'molokai'
	" End loading bundles

	call vundle#end()
endif

filetype plugin indent on     " required!
"End vundle configurations

" Automatically install all loaded bundles when vundle is newly installed
if first_time_install == 1
	echo "Installing Bundles, please ignore key map error messages\n"
	:BundleInstall
endif
" End installing bundles

set number
set wildmenu

set autoindent
set smartindent

set ignorecase
set hlsearch
set incsearch

set splitright
set splitbelow

set backspace=2

set tabstop=4
set shiftwidth=4
"set expandtab

set nowrap
"set virtualedit=all

set tabpagemax=255

set background=dark
set t_Co=256

syntax on

" Disable auto commenting
autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o

let g:ycm_collect_identifiers_from_tag_files = 1
let g:ycm_global_ycm_extra_conf = expand('~/.vim/bundle/YouCompleteMe/cpp/ycm/.ycm_extra_conf.py')

colorscheme molokai
hi Normal ctermfg=252 cterm=bold

hi Type ctermfg=118 cterm=bold
hi Structure ctermfg=118 cterm=bold
hi Macro ctermfg=161 cterm=bold
hi PreCondit ctermfg=161 cterm=bold
hi Function ctermfg=81 cterm=bold

set cursorline

set laststatus =2
set statusline =
"set statusline +=%1*\ %t%*								" file basename
set statusline +=%1*\ %f%*								" file relative path
set statusline +=%1*\ \ %y%*							" file type
set statusline +=%1*[%{&ff},							" file format
set statusline +=%1*%{strlen(&fenc)?&fenc:'none'}]%*	" file encoding
set statusline +=%1*%m%*								" dirty flag
set statusline +=%1*%r%*								" read-only flag
set statusline +=%1*%=									" separator
set statusline +=%1*(%l,%*								" cursor row
set statusline +=%1*%c)/%L%*							" cursor column/total rows
set statusline +=%1*\ \ \ %P%*							" current row/total rows percentage
hi User1 ctermfg=250 ctermbg=236 cterm=bold

nnoremap <C-n> gt
nnoremap <C-p> gT

nnoremap k gk
nnoremap j gj

command BuildDB execute 'call system(''ctags -R && cscope -Rkbq && (find . -name "*.h" -exec echo "-include {}" \; > .clang_complete)'')'

map <expr> vs 'z.:vs %<cr>:cal cursor('.line(".").', '.col(".").')<cr>z.'
map <expr> sp 'z.:sp %<cr>:cal cursor('.line(".").', '.col(".").')<cr>z.'

map <expr> sh '<C-w>h'
map <expr> sl '<C-w>l'
map <expr> sk '<C-w>k'
map <expr> sj '<C-w>j'

map <expr> <Space> '<Leader><Leader>s'

inoremap jk <esc>
inoremap kj <esc>

inoremap <M-h> <C-o>h
inoremap <M-l> <C-o>l
inoremap <M-k> <C-o>k
inoremap <M-j> <C-o>j

inoremap <M-w> <C-o>w
inoremap <M-b> <C-o>b
inoremap <M-e> <C-o>e


" customizable to your ag alias
let g:ag_prg="ag --vimgrep"
" make ag start searching from project root
let g:ag_working_path_mode="r"

" CtrlP: work in project root,
"        if not a project, then current dir
let g:ctrlp_working_path_mode = 'ra'
" invoke CtrlP by :ctrlp (lowercase for convinience)
let g:ctrlp_cmd = 'ctrlp'

nnoremap <silent> <f2> :NERDTreeTabsToggle<cr>
let Tlist_Use_Right_Window = 1
nnoremap <silent> <f3> :TlistToggle<cr><C-w>b

nnoremap <silent> <f5> :w<cr>:Make<cr>

nmap <silent> <F9> :SCCompile<cr>
nmap <silent> <F10> :SCCompileRun<cr>
nnoremap <silent> <f11> :cw<cr>

set switchbuf+=usetab,newtab
command Make execute 'make | copen'
map cn <esc>:cn<cr>
map cp <esc>:cp<cr>

map <expr> tb ':tabe %<cr>:cal cursor('.line(".").', '.col(".").')<cr>'

if has("autocmd")
  au BufReadPost * if line("'\"") > 0 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
endif

if filereadable("./.vimrclocal")
    source .vimrclocal
endif

set showtabline =2
set tabline =%!GenTabLine()

hi TabLine      ctermfg=250 ctermbg=236 cterm=bold
hi TabLineSel   ctermfg=201 ctermbg=236 cterm=bold
hi TabLineFill  ctermfg=236 

function GenTabLine()
	let result = '   '
	let curr_page = tabpagenr()

	let i = 1
	while i <= tabpagenr('$')
		let buflist = tabpagebuflist(i)
		let winnr = tabpagewinnr(i)

		let result .= ' %*'
		let result .= (i == curr_page ? '%#TabLineSel#' : '%#TabLine#')

		let file = bufname(buflist[winnr - 1])
		let file = fnamemodify(file, ':t')

		let is_mod = getbufvar(file, "&modified")
		if is_mod > 0
			let result .= '+ '
		endif

		if file == ''
			let file = '[No Name]'
		endif
		let result .= file . ' '

		let i = i + 1
	endwhile

	let result .= '%T%#TabLineFill#%='
	"let result .= (tabpagenr('$') > 1 ? '%999XX' : 'X')
	return result
endfunction

" Shougo/neocomplete.vim setting
" Disable AutoComplPop.
let g:acp_enableAtStartup = 0
" Use neocomplete.
let g:neocomplete#enable_at_startup = 1
" Use smartcase.
let g:neocomplete#enable_smart_case = 1
" Set minimum syntax keyword length.
let g:neocomplete#sources#syntax#min_keyword_length = 3
let g:neocomplete#lock_buffer_name_pattern = '\*ku\*'

" Define dictionary.
let g:neocomplete#sources#dictionary#dictionaries = {
    \ 'default' : '',
    \ 'vimshell' : $HOME.'/.vimshell_hist',
    \ 'scheme' : $HOME.'/.gosh_completions'
        \ }

" Define keyword.
if !exists('g:neocomplete#keyword_patterns')
    let g:neocomplete#keyword_patterns = {}
endif
let g:neocomplete#keyword_patterns['default'] = '\h\w*'

" Plugin key-mappings.
inoremap <expr><C-g>     neocomplete#undo_completion()
inoremap <expr><C-l>     neocomplete#complete_common_string()

" Recommended key-mappings.
" <CR>: close popup and save indent.
inoremap <silent> <CR> <C-r>=<SID>my_cr_function()<CR>
function! s:my_cr_function()
  return neocomplete#close_popup() . "\<CR>"
  " For no inserting <CR> key.
  " return pumvisible() ? neocomplete#close_popup() : "\<CR>"
endfunction
" <TAB>: completion.
inoremap <expr><TAB>  pumvisible() ? "\<C-n>" : "\<TAB>"
" <C-h>, <BS>: close popup and delete backword char.
inoremap <expr><C-h> neocomplete#smart_close_popup()."\<C-h>"
inoremap <expr><BS> neocomplete#smart_close_popup()."\<C-h>"
inoremap <expr><C-y>  neocomplete#close_popup()
inoremap <expr><C-e>  neocomplete#cancel_popup()
" Close popup by <Space>.
inoremap <expr><Space> pumvisible() ? neocomplete#close_popup()."\<Space>" : "\<Space>"

" Enable omni completion.
autocmd FileType css setlocal omnifunc=csscomplete#CompleteCSS
autocmd FileType html,markdown setlocal omnifunc=htmlcomplete#CompleteTags
autocmd FileType javascript setlocal omnifunc=javascriptcomplete#CompleteJS
autocmd FileType python setlocal omnifunc=pythoncomplete#Complete
autocmd FileType xml setlocal omnifunc=xmlcomplete#CompleteTags
autocmd FileType c set omnifunc=ccomplete#Complete
autocmd FileType cpp set omnifunc=cppcomplete#Complete

" Enable omni completion.
if !exists('g:neocomplete#force_omni_input_patterns')
  let g:neocomplete#force_omni_input_patterns = {}
endif
let g:neocomplete#force_overwrite_completefunc = 1
let g:neocomplete#force_omni_input_patterns.c =
	  \ '[^.[:digit:] *\t]\%(\.\|->\)\w*'
let g:neocomplete#force_omni_input_patterns.cpp =
	  \ '[^.[:digit:] *\t]\%(\.\|->\)\w*\|\h\w*::\w*'
let g:neocomplete#force_omni_input_patterns.objc =
	  \ '\[\h\w*\s\h\?\|\h\w*\%(\.\|->\)'
let g:neocomplete#force_omni_input_patterns.objcpp =
	  \ '\[\h\w*\s\h\?\|\h\w*\%(\.\|->\)\|\h\w*::\w*'
let g:clang_complete_auto = 0
let g:clang_auto_select = 0
"let g:clang_use_library = 1

" For perlomni.vim setting.
" https://github.com/c9s/perlomni.vim
"let g:neocomplete#sources#omni#input_patterns.perl = '\h\w*->\h\w*\|\h\w*::'
" End Shougo/neocomplete.vim setting

" Shougo/neosnippet setting
let g:neosnippet#enable_snipmate_compatibility = 1
" SuperTab like snippets behavior.
imap <expr><TAB> neosnippet#expandable_or_jumpable() ?
\ "\<Plug>(neosnippet_expand_or_jump)"
\: pumvisible() ? "\<C-n>" : "\<TAB>"
smap <expr><TAB> neosnippet#expandable_or_jumpable() ?
\ "\<Plug>(neosnippet_expand_or_jump)"
\: "\<TAB>"

" For snippet_complete marker.
if has('conceal')
	set conceallevel=2 concealcursor=i
endif
" End Shougo/neosnippet setting

" Highlight Class and Function names
au FileType * syn match Paren    "(" contains=cParen,cCppParen
au FileType * syn match cFunction     "\w\+\s*(" contains=Paren
au FileType * syn match cClassScopeFunction    "\w\+\s*::\w\+\s*(" contains=Paren

hi def link cFunction  Function
hi def link cClassScopeFunction Function

" For function header highlighting, not well configured
"au FileType * syn match cFunctionDef "\v\w+\s*\("
"au FileType * syn match cClassScopeFunctionDef "\v\w+\s+\w+\s*::\w+\s*\("
"au FileType * syn keyword Type unsigned singned char bool short int long float double containedin=cClassScopeFunctionDef

"hi cFunctionDef ctermfg=208 cterm=bold
"hi cClassScopeFunctionDef ctermfg=208 cterm=bold
