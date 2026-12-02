{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    k9s # TUI
    kubectl
  ];

  homebrew.brews = [ "helm" ];
}
