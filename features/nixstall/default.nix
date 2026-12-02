# `nixstall`: CLI that adds/removes packages in this repo and runs a rebuild. It edits a Nix file
# directly, so it's pointed at the files that hold the ad-hoc package lists.
{
  inputs,
  pkgs,
  user,
  flakeDir,
  ...
}:
{
  environment.variables = {
    NIXSTALL_NIX_DARWIN_DIR = flakeDir;
    NIXSTALL_PACKAGES_FILE = "${flakeDir}/features/nixstall/packages.nix";
    NIXSTALL_HOMEBREW_FILE = "${flakeDir}/features/homebrew/default.nix";
  };

  home-manager.users.${user}.home.packages = [
    inputs.nixstall.packages.${pkgs.stdenv.hostPlatform.system}.default
  ]
  ++ (import ./packages.nix { inherit inputs pkgs; }).packages;
}
