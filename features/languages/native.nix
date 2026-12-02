# Go, Zig and the C/C++ build toolchain.
{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    autoconf
    automake
    cmake
    gnumake
    go
    libtool
    llvm
    ninja
    pkgconf
    SDL2
    zig
    zlib
  ];
}
