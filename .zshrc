# Interactive shell entry point. Resolve symlinks before locating the modules.
typeset -g DOTFILES_ZSH_DIR="${${(%):-%x}:A:h}/.zsh"
[[ -n ${ZSH_DEBUGRC:-} ]] && zmodload zsh/zprof

# Order matters: paths first, then completion, integrations and plugins.
# Personal aliases load last.
for zsh_module in \
  environment.zsh toolchains.zsh completion.zsh compatibility.zsh \
  fzf.zsh integrations.zsh fzf-git.sh plugins.zsh aliases.zsh; do
  source "$DOTFILES_ZSH_DIR/$zsh_module"
done
unset zsh_module
[[ -n ${ZSH_DEBUGRC:-} ]] && zprof
true
export PATH="/usr/local/bin:$PATH"
alias xper='ssh -o StrictHostKeyChecking=no mmacha@100.96.48.158 -v'
alias xper2='ssh -o StrictHostKeyChecking=no mmacha@100.92.140.77 -v'
