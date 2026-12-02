# The Nix daemon & store: settings, caches, garbage collection, Lix, the Linux builder and Nix tooling.
{
  config,
  inputs,
  pkgs,
  user,
  flakeDir,
  ...
}:
{
  imports = [
    ./lix.nix
    ./builder.nix
  ];

  # Access tokens (e.g. GitHub) are included from a sops secret
  local.secrets.nixAccessTokens = { };

  nix = {
    extraOptions = ''
      !include ${config.sops.secrets.nixAccessTokens.path}
    '';

    settings = {
      experimental-features = "nix-command flakes";
      trusted-users = [
        "@admin"
        user
      ];

      # (cache.nixos.org is already a nix-darwin default)
      substituters = [ "https://nix-community.cachix.org" ];
      trusted-public-keys = [ "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" ];

      max-jobs = 8;
      cores = 0; # all cores per job

      builders-use-substitutes = true; # let the Linux builder pull from caches itself
      warn-dirty = false;
    };

    # Flakes only: no channels to download or evaluate
    channel.enable = false;
    # Make `nix run nixpkgs#foo` and `<nixpkgs>` use the exact nixpkgs this system was built from
    # (no re-download / re-evaluation of a different revision)
    registry.nixpkgs.flake = inputs.nixpkgs;
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

    # Hard-link identical files in the store (disk space)
    optimise.automatic = true;

    gc = {
      automatic = true;
      interval = {
        Hour = 2;
        Minute = 0;
      };
      options = "--delete-older-than 1w";
    };
  };

  environment = {
    variables.NIXPKGS_ALLOW_UNFREE = "1";
    # System-wide: it also needs to be on root's PATH (`sudo nix-cleanup`)
    systemPackages = [
      (pkgs.writeShellScriptBin "nix-cleanup" (builtins.readFile ./cleanup/nix-cleanup.sh))
    ];
  };

  home-manager.users.${user} = {
    home.packages = with pkgs; [
      nil # Nix language server
      nixd # Nix language server
      nixfmt # Nix code formatter
      nix-inspect # Nix inspector
      nix-output-monitor # `nom`: nicer build output
      nix-search # Package search
      nix-zsh-completions
    ];

    home.shellAliases = {
      nixbuild = "darwin-rebuild build --flake ${flakeDir}# --show-trace -L -v |& nom";
      nixswitch = "sudo darwin-rebuild switch --flake ${flakeDir}# --show-trace -L -v |& nom";
      nixfluff = "nix flake --log-format internal-json -v update |& nom --json";
      nixup = "pushd ${flakeDir}; nixfluff; nixswitch; popd";
      nombuild = "nom build ${flakeDir}#darwinConfigurations.${config.networking.hostName}.config.system.build.toplevel";
      nix-gc = "nix-cleanup --user-only";
    };
  };
}
