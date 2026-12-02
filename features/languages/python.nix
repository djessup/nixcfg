{ pkgs, user, ... }:
{
  home-manager.users.${user} = {
    home.packages = with pkgs; [
      hatch
      pkgsStable.micromamba # Conda package manager
      python3
      uv
      virtualenv
    ];

    home.shellAliases.python = "python3";
  };
}
