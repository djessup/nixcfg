#!/usr/bin/env zsh
# Development environment shell initialization
# This script ensures consistent shell experience in nix-shell, nix develop, and direnv

# Load SOPS secrets first
if [ -r "$HOME/.config/sops/secrets-env.sh" ]; then
  . "$HOME/.config/sops/secrets-env.sh"
fi

# Set development environment indicators
export IN_DEV_SHELL=1
export DEV_ENV_ACTIVE=1

# Ensure we're using zsh
if [[ -z "$ZSH_VERSION" ]] && command -v zsh >/dev/null 2>&1; then
  export SHELL="$(command -v zsh)"
  # If we're not already in zsh, switch to it
  if [[ "$0" != *"zsh"* ]]; then
    exec zsh -l
  fi
fi

# Source user's zsh configuration if available and not already sourced
if [[ -n "$ZSH_VERSION" && -f "$HOME/.zshrc" && -z "$ZSHRC_SOURCED" ]]; then
  export ZSHRC_SOURCED=1
  source "$HOME/.zshrc"
fi

# Ensure Oh My Zsh is loaded if available
if [[ -n "$ZSH_VERSION" && -d "$HOME/.oh-my-zsh" && -z "$OH_MY_ZSH_LOADED" ]]; then
  export ZSH="$HOME/.oh-my-zsh"
  if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    export OH_MY_ZSH_LOADED=1
    source "$ZSH/oh-my-zsh.sh"
  fi
fi

# Load development-specific aliases and functions
if [[ -f "$HOME/.dev_aliases" ]]; then
  source "$HOME/.dev_aliases"
fi

# Ensure direnv is properly initialized
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

# Set up development environment prompt if not preserved
if [[ -z "$NIX_SHELL_PRESERVE_PROMPT" && -n "$IN_NIX_SHELL" ]]; then
  export PS1="(nix-shell) $PS1"
elif [[ -z "$NIX_SHELL_PRESERVE_PROMPT" && -n "$DIRENV_IN_ENVRC" ]]; then
  export PS1="(direnv) $PS1"
fi
