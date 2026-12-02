# Development environment specific aliases and functions

# Quick development environment commands
alias dev-status='echo "Development Environment Status:"; echo "IN_NIX_SHELL: $IN_NIX_SHELL"; echo "DIRENV_IN_ENVRC: $DIRENV_IN_ENVRC"; echo "IN_DEV_SHELL: $IN_DEV_SHELL"; echo "SHELL: $SHELL"; echo "ZSH_VERSION: $ZSH_VERSION"'
alias dev-reload='source ~/.dev_shell_init'

# Enhanced development commands
alias nix-shell-zsh='nix-shell --command zsh'
alias nix-develop-zsh='nix develop --command zsh'

# Function to enter a nix-shell with zsh and full configuration
nix-shell-full() {
  nix-shell "$@" --command "source ~/.dev_shell_init && zsh"
}

# Function to enter nix develop with zsh and full configuration
nix-develop-full() {
  nix develop "$@" --command "source ~/.dev_shell_init && zsh"
}

# Function to check if we're in a development environment
in-dev-env() {
  if [[ -n "$IN_NIX_SHELL" || -n "$DIRENV_IN_ENVRC" || -n "$IN_DEV_SHELL" ]]; then
    return 0
  else
    return 1
  fi
}

# Function to show current development environment context
dev-context() {
  if in-dev-env; then
    echo "🔧 Development Environment Active"
    if [[ -n "$IN_NIX_SHELL" ]]; then
      echo "  Type: nix-shell"
      echo "  Name: ${name:-unknown}"
    elif [[ -n "$DIRENV_IN_ENVRC" ]]; then
      echo "  Type: direnv"
      echo "  Directory: $PWD"
    elif [[ -n "$IN_DEV_SHELL" ]]; then
      echo "  Type: development shell"
    fi
    echo "  Shell: $SHELL"
    echo "  ZSH Version: ${ZSH_VERSION:-not available}"
  else
    echo "❌ No development environment detected"
  fi
}
