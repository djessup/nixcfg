{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;

    config.global = {
      strict_env = false; # preserve shell environment when entering dev environments
      load_dotenv = true;
    };

    # Helpers available in .envrc files
    stdlib = builtins.readFile ./direnvrc.sh;
  };

  # Reduce direnv noise
  home.sessionVariables.DIRENV_LOG_FORMAT = "";

  programs.zsh.initContent = builtins.readFile ./dev-env-detect.zsh;
}
