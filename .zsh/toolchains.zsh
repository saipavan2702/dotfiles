# Use Homebrew Node until the first nvm command.
for nvm_init in "${NVM_DIR:-$HOME/.nvm}/nvm.sh" /opt/homebrew/opt/nvm/nvm.sh /usr/local/opt/nvm/nvm.sh; do
  if [[ -r "$nvm_init" ]]; then
    typeset -g _dotfiles_nvm_init="$nvm_init"
    nvm() {
      unfunction nvm
      export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
      source "$_dotfiles_nvm_init" --no-use
      unset _dotfiles_nvm_init
      nvm "$@"
    }
    break
  fi
done
unset nvm_init

# Java 17: reuse a valid inherited JAVA_HOME before asking macOS.
if [[ -z ${JAVA_HOME:-} || ! -d "$JAVA_HOME" ]]; then
  java_home_candidate=""

  if [[ -x /usr/libexec/java_home ]]; then
    # Skip the macOS Java install prompt when no JDK is registered.
    java_jdk_bundles=(
      "$HOME"/Library/Java/JavaVirtualMachines/*(N-/)
      /Library/Java/JavaVirtualMachines/*(N-/)
      /System/Library/Java/JavaVirtualMachines/*(N-/)
      /System/Library/Frameworks/JavaVM.framework/Versions/CurrentJDK(N-/)
    )
    if (( ${#java_jdk_bundles} )); then
      java_home_candidate="$(/usr/libexec/java_home -v 17 2>/dev/null)"
    fi
    unset java_jdk_bundles
  elif (( $+commands[java] )); then
    java_home_candidate="${commands[java]:A:h:h}"
  fi

  [[ -d "$java_home_candidate" ]] && export JAVA_HOME="$java_home_candidate"
  unset java_home_candidate
fi

# Prefer the current Homebrew or SDKMAN install over an inherited Maven path.
_dotfiles_setup_maven_home() {
  local candidate
  local -a homes=(
    /opt/homebrew/opt/maven
    /usr/local/opt/maven
    "$HOME/.sdkman/candidates/maven/current"
    "${M3_HOME:-}"
    "${MAVEN_HOME:-}"
  )
  (( $+commands[mvn] )) && homes+=("${commands[mvn]:A:h:h}")

  for candidate in "${homes[@]}"; do
    [[ -n "$candidate" && -x "$candidate/bin/mvn" ]] || continue
    export M3_HOME="$candidate" MAVEN_HOME="$candidate"
    return
  done
  unset M3_HOME MAVEN_HOME
}
_dotfiles_setup_maven_home
unfunction _dotfiles_setup_maven_home
export MAVEN_OPTS="${MAVEN_OPTS:---add-opens java.base/java.lang=ALL-UNNAMED}"

# Drop old tool versions inherited from a parent shell.
path=(${path:#/opt/homebrew/lib/ruby/gems/3.4.0/bin})
path=(${path:#$HOME/Library/Python/3.9/bin})
path=(${path:#$HOME/Downloads/apache-maven-*/bin})

# Keep locally installed tools first, even when Homebrew provides the same command.
toolchain_paths=(/usr/local/bin)
[[ -d /opt/homebrew/opt/ruby/bin ]] && toolchain_paths+=(/opt/homebrew/opt/ruby/bin)
[[ -d /opt/homebrew/bin ]] && toolchain_paths+=(/opt/homebrew/bin)
[[ -n ${JAVA_HOME:-} && -d "$JAVA_HOME/bin" ]] && toolchain_paths+=("$JAVA_HOME/bin")
toolchain_paths+=("$HOME/.local/bin")

path=("${toolchain_paths[@]}" "${path[@]}")
[[ -n ${M3_HOME:-} && -d "$M3_HOME/bin" ]] && path+=("$M3_HOME/bin")
typeset -U path PATH
unset toolchain_paths

(( $+commands[nvim] )) && export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-${EDITOR:-vi}}"

# SDKMAN: initialise only when the sdk command is first used.
export SDKMAN_DIR="$HOME/.sdkman"
if [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
  sdk() {
    unfunction sdk
    source "$SDKMAN_DIR/bin/sdkman-init.sh"
    sdk "$@"
  }
fi
