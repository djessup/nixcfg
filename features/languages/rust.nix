{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    cargo-bloat # Find code bloat
    cargo-diet # Crate size optimizer
    rust-motd
    rustup # Toolchain installer
  ];

  homebrew.brews = [ "sccache" ];
}
