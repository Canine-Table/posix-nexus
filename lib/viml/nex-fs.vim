function! NxVimVersion()
	if has('nvim') && stridx($VIMRUNTIME, "nvim") >= 0
		let  g:nex['vim']['version'] = "nvim"
		return NxNeoVimPaths()
	elseif v:version < 900
		let g:nex['vim']['version'] = "vim"
	else
		let g:nex['vim']['version'] = "vim9"
		if filereadable($VIMRUNTIME . '/defaults.vim')
			echo 'loading defaults'
			source $VIMRUNTIME/defaults.vim
		endif
	endif
	if g:nex['os'] == 'win32'
		let tmpa = $HOME . "/vimfiles/"
	else
		let tmpa = $HOME . "/.vim/"
	endif
	let g:nex_src['vim']['data'] = tmpa
	let g:nex_src['vim']['cache'] = tmpa
	let g:nex_src['vim']['config'] = tmpa
	call NxContainer(g:nex_src['vim']['config'] . "/pack/")
endfunction

function! NxBaseName(arg)
	return substitute(a:arg, '.*/', '', 'g')
endfunction

function! NxContainer(...)
	if a:000 != []
		for a in a:000
			if ! (empty(a) || isdirectory(a))
				call mkdir(a, 'p')
			endif
		endfor
	endif
endfunction

function! NxDirectory(dir)
	let perms = getfperm(a:dir)
	return perms =~# 'r' && perms =~# 'x'
endfunction

function! NxNeoVimPaths()
	if g:nex.os == 'win32'
		let g:nex_src['vim']['data'] = $HOME . '/AppData/Local/nvim/'
		let g:nex_src['vim']['config'] = $HOME . '/AppData/Local/nvim-data/'
		let g:nex_src['vim']['cache'] = $HOME . '/AppData/Local/nvim-cache/'
	else
		let g:nex_src['vim']['data'] = $HOME . '/.local/share/nvim/'
		let g:nex_src['vim']['config'] = $HOME . '/.config/nvim/'
		let g:nex_src['vim']['cache'] = $HOME . '/.cache/nvim/'
	endif
endfunction

function! NxGlobalVariableLogger(f = '', v = '')
	" Open a log file for writing
	let logfile = expand(g:nex_src['log'] . strftime("%Y-%m-%d_%H_%M_%S-") . (type(a:f) == v:t_string && a:f != "" ? a:f : NxRandomChars()) . '.log')
	call writefile([], logfile)  " clear file first
	" Loop through all global variables
	for [name, Value] in items(g:)
		if name =~# '^' . a:v
			" Format like awk: key => value
			call writefile([name . '  =>  ' . string(Value)], logfile, 'a')
		endif
	endfor
	echo "variables written to " . logfile
endfunction

function! NxCaptureCmd(cmd) abort
  let l:save_t = getreg('t')
  let l:save_t_type = getregtype('t')

  try
    redir @p
      silent execute a:cmd
    redir END

    enew
    setlocal buftype=nofile bufhidden=wipe noswapfile
    put! p
    if line('$') > 1 && getline('$') ==# ''
      silent $delete _
    endif
  finally
    call setreg('t', l:save_t, l:save_t_type)
  endtry

endfunction

function! NxInsertCmdAtCursor(cmd) abort
  let l:save_t = getreg('t')
  let l:save_t_type = getregtype('t')
  let l:orig_line = line('.')
  let l:orig_col = col('.')

  try
    redir @t
      silent execute a:cmd
    redir END

    " Paste register t below the current cursor line (use 'put! t' for above)
    put t

    " Trim trailing blank line left by :put if needed
    if line('$') > 1 && getline('$') ==# ''
      silent $delete _
    endif

    " Return cursor to its original line and column
    call cursor(l:orig_line, l:orig_col)
  finally
    call setreg('t', l:save_t, l:save_t_type)
  endtry
endfunction

