# Lix as the system's Nix.
{ pkgs, ... }:
{
  nix.package = pkgs.lixPackageSets.stable.lix;

  # Use Lix's builds of these Nix-adjacent tools so they don't pull in a second Nix.
  # (nix-direnv is deliberately excluded: recursion issues.)
  nixpkgs.overlays = [
    (final: _prev: {
      inherit (final.lixPackageSets.stable)
        nixpkgs-review
        nix-eval-jobs
        nix-fast-build
        colmena
        ;
    })
  ];
}
