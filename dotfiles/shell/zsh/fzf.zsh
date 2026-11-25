# fzf shell integration requires fzf 0.48 or newer.
# Restoring fzf's saved ZLE options requires a terminal.
[[ -o interactive && -t 0 && -t 1 ]] || return 0

if (( $+commands[fzf] )); then
    () {
        local integration
        if integration=$(fzf --zsh); then
            eval "$integration"
            if (( $+widgets[fzf-cd-widget] )); then
                bindkey -M emacs '^O' fzf-cd-widget
                bindkey -M emacs '^[c' capitalize-word
            fi
        else
            print -u2 -- 'zsh: fzf shell integration requires fzf 0.48 or newer'
        fi
    }
fi
