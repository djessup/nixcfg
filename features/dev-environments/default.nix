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

    shellInit = builtins.replaceStrings [ "@zsh@" "@home@" ] [ "${pkgs.zsh}" home ] (
      builtins.readFile ./shell-init.sh
    );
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
