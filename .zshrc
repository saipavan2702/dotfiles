# Interactive shell entry point. Resolve symlinks before locating the modules.
typeset -g DOTFILES_ZSH_DIR="${${(%):-%x}:A:h}/.zsh"
[[ -n ${ZSH_DEBUGRC:-} ]] && zmodload zsh/zprof

# Order matters: paths first, then completion, integrations and plugins.
# Personal aliases load last.
for zsh_module in \
  environment.zsh toolchains.zsh completion.zsh compatibility.zsh \
  fzf.zsh integrations.zsh fzf-git.sh plugins.zsh maintenance.zsh aliases.zsh; do
  source "$DOTFILES_ZSH_DIR/$zsh_module"
done
unset zsh_module
[[ -n ${ZSH_DEBUGRC:-} ]] && zprof
true
