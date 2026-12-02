# Per-project development environments: direnv + nix-direnv, devenv, and making sure dev shells
# (nix-shell / nix develop / direnv) drop into the same zsh setup as a normal terminal.
{
  config,
  pkgs,
  user,
  ...
}:
let
  home = config.users.users.${user}.home;
in
{
  environment = {
    systemPackages = [ pkgs.devenv ];

    variables = {
      DEVENV_SHELL = "${pkgs.zsh}/bin/zsh";
      DEVENV_SHELL_INIT = "${home}/.dev_shell_init";
    };

    # Switch to the user's zsh when a dev shell starts in another shell
    shellInit = ''
      if [ -n "$IN_NIX_SHELL" ] || [ -n "$DIRENV_IN_ENVRC" ]; then
        # If we're in a development environment and not already in zsh
        if [ "$0" != "zsh" ] && [ -z "$ZSH_VERSION" ] && command -v zsh >/dev/null 2>&1; then
          export SHELL="${pkgs.zsh}/bin/zsh"
          if [ -f "${home}/.zshrc" ]; then
            exec zsh -l
          fi
        fi
      fi
    '';
  };

  home-manager.users.${user} = {
    imports = [
      ./direnv.nix
      ./shell-init.nix
    ];

    # Keep the prompt as configured when inside nix shells
    home.sessionVariables.NIX_SHELL_PRESERVE_PROMPT = "1";
  };
}
