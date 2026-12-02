# Switch to the user's zsh when a dev shell starts in another shell.
# Placeholders (@zsh@, @home@) are filled in by default.nix.
if [ -n "$IN_NIX_SHELL" ] || [ -n "$DIRENV_IN_ENVRC" ]; then
  # If we're in a development environment and not already in zsh
  if [ "$0" != "zsh" ] && [ -z "$ZSH_VERSION" ] && command -v zsh >/dev/null 2>&1; then
    export SHELL="@zsh@/bin/zsh"
    if [ -f "@home@/.zshrc" ]; then
      exec zsh -l
    fi
  fi
fi
