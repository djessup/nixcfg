{ lib, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    # Skip compinit's security scan when the dump is < 24h old (~400ms faster startup)
    completionInit = ''
      autoload -Uz compinit
      if [[ -n ''${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
        # Dump file is newer than 24 hours, skip security check
        compinit -C -i
      else
        # Dump file is old or missing, run security check
        compinit -i
      fi
    '';
    autosuggestion.enable = true;

    history = {
      append = true;
      expireDuplicatesFirst = true;
      extended = true;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      saveNoDups = true;
      share = true;
      save = 1000000;
      size = 1000000;
    };

    sessionVariables = {
      ASDF_DATA_DIR = "$HOME/.asdf";
      TERM = "xterm-256color";
      LANG = "en_US.UTF-8";

      # OMZ speedups (must be set before oh-my-zsh loads)
      DISABLE_AUTO_UPDATE = "true"; # no update checks; use `omz update`
      DISABLE_MAGIC_FUNCTIONS = "true"; # no bracketed-paste-magic / url-quote-magic
      DISABLE_COMPFIX = "true"; # no insecure-fpath checks
      # Autosuggest speedups
      ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE = "20"; # KB of buffer to consider
      ZSH_AUTOSUGGEST_USE_ASYNC = "1"; # don't block the prompt
    };

    initContent = ''
      # Load SOPS-managed secrets into environment
      if [[ -r "$HOME/.config/sops/secrets-env.sh" ]]; then
        . "$HOME/.config/sops/secrets-env.sh"
      fi
    '';

    oh-my-zsh = {
      enable = true;
      extraConfig = lib.replaceStrings [ "@shell@" ] [ "zsh" ] (builtins.readFile ./extra-config.sh);
      plugins = [
        "aws"
        "brew"
        "direnv"
        "docker"
        "fzf"
        "git"
        "history"
        "iterm2"
        "kubectl"
        "macos"
        "zsh-interactive-cd"
      ];
    };
  };
}
