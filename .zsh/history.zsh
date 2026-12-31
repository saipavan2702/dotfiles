export ATUIN_CONFIG_DIR="$DOTFILES_ZSH_DIR/atuin"
[[ -o zle && -t 0 ]] || return 0

# Ctrl-X Ctrl-R still searches the original Zsh history.
if [[ -n ${widgets[fzf-history-widget]} ]]; then
  bindkey '^X^R' fzf-history-widget
fi

# Leave Ctrl-R with fzf if Atuin isn't available.
[[ -r "$ATUIN_CONFIG_DIR/config.toml" ]] || return 0
_dotfiles_cached_init atuin init zsh --disable-up-arrow --disable-ctrl-r || return 0
source "$REPLY" || return 0
(( $+functions[_atuin_preexec] )) || return 0

# Remember leading spaces before Zsh strips them in preexec.
_dotfiles_history_line() {
  typeset -g _dotfiles_private=0
  [[ $1 == [[:space:]]* ]] && _dotfiles_private=1
  return 0
}

_dotfiles_history_start() {
  if (( _dotfiles_private )) || [[ $1 == [[:space:]]* ]]; then
    unset ATUIN_HISTORY_ID
    return 0
  fi
  _atuin_preexec "$@"
}

add-zsh-hook zshaddhistory _dotfiles_history_line
add-zsh-hook -d preexec _atuin_preexec
add-zsh-hook preexec _dotfiles_history_start
bindkey '^R' atuin-search
