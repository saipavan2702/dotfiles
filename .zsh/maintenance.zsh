# Record installed revisions only on an explicit refresh.
_dotfiles_versions() {
  emulate -L zsh
  setopt pipefail
  local item rev
  for item in bin/zinit.git plugins/Aloxaf---fzf-tab plugins/zsh-users---zsh-autosuggestions; do
    rev=$(command git -C "$HOME/.zinit/$item" rev-parse HEAD) || return 1
    print -r -- "$item $rev"
  done
  local -a bins=("$HOME"/.zinit/plugins/michel-kraemer---zsh-patina/zsh-patina-*/zsh-patina(N*))
  (( $#bins )) || { print -u2 'Missing Patina'; return 1; }
  (cd "$HOME/.zinit" && command shasum -a 256 "${bins[1]#$HOME/.zinit/}")
}

zsh-lock() {
  emulate -L zsh
  local versions
  versions=$(_dotfiles_versions) || return 1
  print -r -- "$versions" >| "$DOTFILES_ZSH_DIR/plugins.lock"
}

zsh-doctor() {
  emulate -L zsh
  local tool versions rc=0
  for tool in git fzf atuin starship zoxide bat eza python3; do
    command -v "$tool" || { print "Missing $tool"; rc=1; }
  done
  versions=$(_dotfiles_versions) || return 1
  diff -u "$DOTFILES_ZSH_DIR/plugins.lock" - <<< "$versions" || rc=1
  [[ -s "$ZSH_COMPDUMP" ]] || { print 'Missing completion dump'; rc=1; }
  local key widget binding
  for key widget in '^I' fzf-tab-complete '^R' atuin-search '^X^R' fzf-history-widget; do
    binding=$(bindkey "$key")
    print -r -- "$binding"
    [[ ${binding##* } == "$widget" ]] || { print "Expected $key to run $widget"; rc=1; }
  done
  (( rc )) || print 'Shell checks passed'
  return $rc
}

zsh-bench() {
  command python3 "$DOTFILES_ZSH_DIR/bench.py" "$@"
}
