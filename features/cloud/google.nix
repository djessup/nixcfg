{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = [ pkgs.google-cloud-sdk ];
}
