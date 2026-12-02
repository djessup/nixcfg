{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    bun
    nodejs
    pnpm
  ];

  homebrew.brews = [ "nvm" ]; # node version manager
}
