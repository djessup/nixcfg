{
  description = "Work MacBook Pro (nix-darwin) system flake";

  inputs = {
    # Package sets
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # Fallback for the few packages that are broken/slow to build on unstable (see `pkgs.pkgsStable`)
    nixpkgsStable.url = "github:NixOS/nixpkgs/nixpkgs-26.11";

    # System & user environment frameworks
    darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Feature-specific modules
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal / private packages & data
    klam-shucker = {
      # AWS credential_process wrapper for Adobe KLAM CLI
      url = "git+ssh://git@github.com/AdobeManagedServices-Innovation/klam-shucker.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-secrets = {
      # Private secrets repo (refresh with `nix flake update nix-secrets`)
      url = "github:djessup/nix-secrets";
      flake = false;
    };
    nixstall = {
      url = "github:djessup/nixstall";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Re-enabling features/github-runners needs these two (see that module's header):
    #   github-nix-ci.url = "github:juspay/github-nix-ci";
    #   agenix = { url = "github:ryantm/agenix"; inputs.nixpkgs.follows = "nixpkgs"; };
  };

  # Build with: darwin-rebuild build --flake .#jessup-m3
  outputs =
    inputs@{ nixpkgs, darwin, ... }:
    let
      # Every host is `hosts/<hostname>/default.nix`, which opts in to features/*.
      mkDarwinHost =
        {
          hostname,
          user,
          system ? "aarch64-darwin",
          flakeDir ? "/etc/nix-darwin",
        }:
        darwin.lib.darwinSystem {
          inherit system;
          specialArgs = { inherit inputs user flakeDir; };
          modules = [ (./hosts + "/${hostname}") ];
        };
    in
    {
      darwinConfigurations.jessup-m3 = mkDarwinHost {
        hostname = "jessup-m3";
        user = "jessup";
      };

      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt-tree;
    };
}
