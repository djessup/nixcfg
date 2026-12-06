# System-wide fonts (available to every app; no need to also install them as user packages).
{ pkgs, ... }:
{

  homebrew = {
    casks = [
      "font-monaspace"
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    # nerd-fonts.monaspace # Monaspace with icons
    font-awesome # Icon font
    hack-font
    meslo-lgs-nf # Powerline font
    # monaspace # https://monaspace.githubnext.com/
    noto-fonts
  ];
}
