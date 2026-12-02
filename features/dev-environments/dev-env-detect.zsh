# Development environment detection and setup
if [[ -n "$IN_NIX_SHELL" || -n "$DIRENV_IN_ENVRC" || -n "$IN_DEV_SHELL" ]]; then
  export DEV_ENV_ACTIVE=1

  # Ensure prompt shows development environment status
  if [[ -z "$NIX_SHELL_PRESERVE_PROMPT" ]]; then
    export PS1="(dev) $PS1"
  fi

  # Load any development-specific aliases or functions
  if [[ -f "$HOME/.dev_aliases" ]]; then
    source "$HOME/.dev_aliases"
  fi
fi
