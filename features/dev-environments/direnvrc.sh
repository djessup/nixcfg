# Make sure the user's zsh configuration is loaded in development environments
use_zsh_config() {
  if [[ -f "$HOME/.zshrc" && -n "$ZSH_VERSION" ]]; then
    source "$HOME/.zshrc"
  fi

  if [[ -n "$ZSH_VERSION" && -d "$HOME/.oh-my-zsh" ]]; then
    export ZSH="$HOME/.oh-my-zsh"
    if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
      source "$ZSH/oh-my-zsh.sh"
    fi
  fi
}

# Set up a development environment with zsh
use_dev_shell() {
  if [[ -z "$ZSH_VERSION" ]] && command -v zsh >/dev/null 2>&1; then
    export SHELL="$(command -v zsh)"
  fi

  use_zsh_config

  export IN_DEV_SHELL=1
  export DIRENV_IN_ENVRC=1
}

# Use a specific Node.js version via nvm
use_nvm() {
  local node_version=$1

  nvm_sh=$HOME/.nvm/nvm.sh
  if [[ -e $nvm_sh ]]; then
    source $nvm_sh
    nvm use $node_version
  fi
}
