{
  # Main system description
  description = "Work MacBook Pro (Darwin) system flake";

  /*
    TODO:
    - Setup https://github.com/aloshy-ai/nix-mcp-servers/ ?
  */

  # External dependencies and inputs
  inputs = {
    # Core Nix packages
    nixpkgsStable.url = "github:NixOS/nixpkgs/nixpkgs-26.11"; # was: 26.05-darwin
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable"; # was pinned: 0390e69d8d8569776ceefd5ec424eb8e21dfed85
    # Darwin (macOS) system configuration framework
    darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs"; # Use the same nixpkgs as defined above
    };
    # User environment management framework
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs"; # Use the same nixpkgs as defined above
    };
    # Integration for managing Homebrew packages with Nix
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    # Optional: Declarative tap management
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    # Nix User Repository for community packages
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs"; # Use the same nixpkgs as defined above
    };
    # Nixvim module
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs"; # Use the same nixpkgs as defined above
    };
    # SOPS-nix secrets module
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Agenix module (provides top-level `age.*` options expected by github-nix-ci)
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Mise-in-place dev environment manager
    # mise-flake = {
    #   url = "github:jdx/mise";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # Github self-hosted runners
    github-nix-ci = {
      url = "github:juspay/github-nix-ci";
    };

    # AWS credential_process wrapper for Adobe KLAM CLI 
    klam-shucker = {
      url = "git+ssh://git@github.com/AdobeManagedServices-Innovation/klam-shucker.git";
      # url = "github:AdobeManagedServices-Innovation/klam-shucker"; # this version throws 404 err :/
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Private secrets repo (refresh with `nix flake update nix-secrets`)
    nix-secrets = {
      url = "github:djessup/nix-secrets";
      flake = false;
    };

    nixstall = {
      url = "github:djessup/nixstall";
    };
  };

  # Build darwin flake using:
  # $ darwin-rebuild build --flake .#jessup-m3
  outputs =
    inputs@{
      self,
      darwin,
      home-manager,
      nix-homebrew,
      homebrew-core,
      homebrew-cask,
      sops-nix,
      agenix,
      ...
    }:
    {
      # System configurations
      darwinConfigurations =
        let
          # Define the username once for reuse
          user = "jessup";
        in
        {
          # MacBook Pro configuration
          jessup-m3 = darwin.lib.darwinSystem {
            system = "aarch64-darwin"; # Apple Silicon (e.g. M3 Max)
            # Forward arguments to modules
            specialArgs = { inherit inputs user; };
            # Include configuration modules
            modules = [
              ./darwin # System-wide Darwin settings
              ./user # User-specific settings
              home-manager.darwinModules.home-manager # User home environment management
              nix-homebrew.darwinModules.nix-homebrew # Homebrew integration
              {
                nix-homebrew = {
                  # Optional: Declarative tap management
                  taps = {
                    "homebrew/homebrew-core" = homebrew-core;
                    "homebrew/homebrew-cask" = homebrew-cask;
                  };

                  # Optional: Enable fully-declarative tap management
                  #
                  # With mutableTaps disabled, taps can no longer be added imperatively with `brew tap`.
                  mutableTaps = true;

                  # Optional: Declarative Homebrew tap trust entries.
                  #
                  # Note: The trust entries are _not_ removed if you remove them from those lists!
                  # Use the `brew untrust` command to remove a trust entry.
                  trust = {
                    formulae = [ ];
                    casks = [ ];
                    commands = [ ];
                    taps = [ ];
                  };
                };
              }
              # Optional: Align homebrew taps config with nix-homebrew
              ({config, ...}: {
                homebrew.taps = builtins.attrNames config.nix-homebrew.taps;
              })
              sops-nix.darwinModules.sops # Secrets module (SOPS)
              agenix.darwinModules.default # Provide `age.*` option namespace
              inputs.github-nix-ci.darwinModules.default # GitHub self-hosted runners
            ];
          };
        };
    };
}
