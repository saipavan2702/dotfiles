# Run zsh-update manually. Open a new tab to pick up the changes.
zsh-update() {
  if (( ! $+functions[zinit] )); then
    print -u2 'zsh-update: Zinit is not loaded'
    return 1
  fi

  print -r -- 'Updating Zinit and its plugins...'
  zinit self-update || return
  zinit update --all || return

  print -r -- 'Shell updates complete. Open a new terminal tab to load them.'
}

zsh-doctor() {
  emulate -L zsh
  local tool key widget binding
  local failed=0

  for tool in git fzf atuin starship zoxide bat eza python3; do
    if ! command -v "$tool"; then
      print "Missing $tool"
      failed=1
    fi
  done

  if [[ ! -s "$ZSH_COMPDUMP" ]]; then
    print 'Missing completion dump'
    failed=1
  fi

  for key widget in '^I' fzf-tab-complete '^R' atuin-search '^X^R' fzf-history-widget; do
    binding=$(bindkey "$key")
    print -r -- "$binding"
    if [[ ${binding##* } != "$widget" ]]; then
      print "Expected $key to run $widget"
      failed=1
    fi
  done

  (( failed )) && return 1
  print 'Shell checks passed'
}

ztprof() {
  time ZSH_DEBUGRC=1 zsh -i -c exit
}

zsh-bench() {
  command python3 "$DOTFILES_ZSH_DIR/bench.py" "$@"
}
