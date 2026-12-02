# Foundation: the primary user account, nixpkgs configuration and the home-manager wiring that every
# other feature builds on (features add home config via `home-manager.users.${user}`).
{
  inputs,
  pkgs,
  user,
  flakeDir,
  ...
}:
{
  imports = [ inputs.home-manager.darwinModules.home-manager ];

  system = {
    primaryUser = user;
    # Record the git revision this system was built from
    configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  };

  users.users.${user} = {
    name = user;
    home = "/Users/${user}";
    isHidden = false;
    shell = pkgs.zsh;
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [
      # `pkgs.pkgsStable.<name>`: pin individual packages to the stable channel. Lazy, so the
      # second nixpkgs is only evaluated when something actually references it.
      (final: _prev: {
        pkgsStable = import inputs.nixpkgsStable {
          inherit (final.stdenv.hostPlatform) system;
          config.allowUnfree = true;
        };
      })
    ];
  };

  environment = {
    systemPackages = [ pkgs.coreutils ];
    shells = [
      pkgs.bash
      pkgs.zsh
    ];
  };

  home-manager = {
    useGlobalPkgs = true; # Reuse the system nixpkgs (no second evaluation)
    useUserPackages = true; # Install into the user profile
    backupFileExtension = "before-hm-$(date +%Y-%m-%d-%H%M)";
    verbose = true;
    extraSpecialArgs = { inherit inputs user flakeDir; };

    # Option modules available to every feature (local.dock, services.awsKeyRotation, ...)
    sharedModules = [ ../../modules/home ];

    users.${user} = {
      programs.home-manager.enable = true;
      # Required by home-manager, do not change
      home.stateVersion = "24.11";

      # Skip building option-reference manuals: by far the slowest part of a home-manager
      # evaluation (every nixvim/home-manager option is rendered) and never read here.
      manual = {
        manpages.enable = false;
        html.enable = false;
        json.enable = false;
      };
    };
  };
}
