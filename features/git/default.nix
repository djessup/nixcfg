# Git: identities per GitHub owner/path (commit signing, SSH keys, URL rewrites) and git tooling.
{ pkgs, user, ... }:
{
  home-manager.users.${user} = {
    imports = [ ./home.nix ];

    # git + git-lfs themselves come from programs.git
    home.packages = with pkgs; [
      gh
      git-cliff # Changelog generator
      git-extras
    ];
  };

  homebrew.brews = [
    "gittower/tap/git-flow-next"
    "smimesign"
  ];
}
