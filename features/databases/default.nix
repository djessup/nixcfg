{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    github-to-sqlite
    sqlite
    sqlite-analyzer
    sqlite-utils
    sqlite-web # Web UI
    sqlitebrowser # GUI
  ];
}
