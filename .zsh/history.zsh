# Keep fzf on Ctrl-X Ctrl-R for older history and as the startup fallback.
if [[ -o zle && -t 0 && -n ${widgets[fzf-history-widget]} ]]; then
  bindkey '^X^R' fzf-history-widget
fi
export ATUIN_CONFIG_DIR="$DOTFILES_ZSH_DIR/atuin"
if [[ -o zle && -t 0 && -r "$ATUIN_CONFIG_DIR/config.toml" ]] &&
    _dotfiles_cached_init atuin init zsh --disable-up-arrow --disable-ctrl-r; then
  if source "$REPLY" && (( $+functions[_atuin_preexec] )); then
    # Zsh can strip whitespace before preexec. Remember the original line.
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
  fi
fi
