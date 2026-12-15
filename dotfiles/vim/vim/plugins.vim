function! DotfilesPlugins(manifest) abort
    let g:dotfiles_missing_plugins = []
    let l:manager = expand('~/.vim/autoload/plug.vim')

    " Bootstrap vim-plug using the official automatic-installation recipe.
    " https://github.com/junegunn/vim-plug/wiki/tips#automatic-installation
    if !filereadable(l:manager)
        if executable('curl')
            " Publish only a complete download so a failed attempt can be retried.
            let l:download = l:manager . '.tmp'
            call system('curl -fLo ' . shellescape(l:download)
                        \ . ' --create-dirs --connect-timeout 10 --max-time 60 '
                        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim')
            if v:shell_error != 0 || rename(l:download, l:manager) != 0
                call delete(l:download)
                echomsg 'dotfiles: vim-plug download failed; restart Vim to retry'
            endif
        else
            echomsg 'dotfiles: curl is required to install vim-plug automatically'
        endif
    endif

    if filereadable(l:manager)
        execute 'source' fnameescape(l:manager)
        call plug#begin(expand('~/.vim/plugged'))
    endif

    " Declare the same plugins as Neovim without installing missing ones.
    for l:plugin in json_decode(join(readfile(a:manifest), "\n"))
        if filereadable(l:manager)
            call plug#(l:plugin.src, {'as': l:plugin.name})
        endif

        if !filereadable(l:manager) || !isdirectory(expand('~/.vim/plugged/') . l:plugin.name)
            call add(g:dotfiles_missing_plugins, l:plugin.name)
        endif
    endfor

    " Enable installed plugins and select the appropriate setup hint.
    if filereadable(l:manager)
        call plug#end()
        let g:dotfiles_plugin_hint = ':PlugInstall'
    else
        let g:dotfiles_plugin_hint = 'install vim-plug in ~/.vim/autoload/plug.vim, then :PlugInstall'
    endif
endfunction
