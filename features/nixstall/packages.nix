# Packages added ad hoc with `nixstall add <pkg>` (see default.nix). Once a package has found a
# permanent home, move it into the feature it belongs to (e.g. features/cloud, features/languages).
{ inputs, pkgs, ... }:
{
  packages = with pkgs; [
    #
    # PACKAGES BELOW THIS LINE WERE ADDED WITH:
    #   nixstall add <pkg>
    #
  ];
}
