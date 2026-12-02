# Neovim, configured declaratively with nixvim (default editor, vi/vim aliases).
{ inputs, user, ... }:
{
  home-manager.users.${user} = {
    imports = [
      inputs.nixvim.homeModules.nixvim
      ./home.nix
    ];

    # Don't render nixvim's option manpages on every build
    programs.nixvim.enableMan = false;
  };
}
