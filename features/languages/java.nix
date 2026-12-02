{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    ant
    jdk17
  ];

  homebrew.brews = [
    "jenv" # java version manager
    "mvnvm" # maven version manager
  ];
}
