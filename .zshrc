# Follow the ~/.zshrc symlink back to this repo.
typeset -g DOTFILES_ZSH_DIR="${${(%):-%x}:A:h}/.zsh"
[[ -n ${ZSH_DEBUGRC:-} ]] && zmodload zsh/zprof

source "$DOTFILES_ZSH_DIR/environment.zsh"
source "$DOTFILES_ZSH_DIR/toolchains.zsh"
source "$DOTFILES_ZSH_DIR/completion.zsh"
source "$DOTFILES_ZSH_DIR/compatibility.zsh"

# Load fzf before fzf-tab so Tab keeps its completion binding.
source "$DOTFILES_ZSH_DIR/fzf.zsh"
source "$DOTFILES_ZSH_DIR/integrations.zsh"
source "$DOTFILES_ZSH_DIR/fzf-git.sh"
source "$DOTFILES_ZSH_DIR/plugins.zsh"

source "$DOTFILES_ZSH_DIR/maintenance.zsh"
source "$DOTFILES_ZSH_DIR/aliases.zsh"

if [[ -n ${ZSH_DEBUGRC:-} ]]; then
  zprof
fi
