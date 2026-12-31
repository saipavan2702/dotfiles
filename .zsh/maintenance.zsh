# Update the shell's separately managed components through one entry point.
# Stop on failure, and let a new shell load the updated plugin binaries.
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
  local tool key widget binding rc=0

  for tool in git fzf atuin starship zoxide bat eza python3; do
    command -v "$tool" || { print "Missing $tool"; rc=1; }
  done
  [[ -s "$ZSH_COMPDUMP" ]] || { print 'Missing completion dump'; rc=1; }

  for key widget in '^I' fzf-tab-complete '^R' atuin-search '^X^R' fzf-history-widget; do
    binding=$(bindkey "$key")
    print -r -- "$binding"
    [[ ${binding##* } == "$widget" ]] || { print "Expected $key to run $widget"; rc=1; }
  done

  (( rc )) || print 'Shell checks passed'
  return $rc
}

ztprof() {
  time ZSH_DEBUGRC=1 zsh -i -c exit
}

zsh-bench() {
  command python3 "$DOTFILES_ZSH_DIR/bench.py" "$@"
}
