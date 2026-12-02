{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    azure-cli
    azure-storage-azcopy
  ];
}
