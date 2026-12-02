# Homebrew (via nix-homebrew): installation, taps and the catch-all formula list.
# Formulae/casks that belong to a capability are declared by that feature (`homebrew.brews`/`casks`);
# only ungrouped formulae live here (`nixstall add --brew` appends to this list).
# !! Where possible, prefer nixpkgs over Homebrew for better portability. !!
{ inputs, user, ... }:
let
  # Taps whose formulae/casks are trusted without prompting
  trustedTaps = [
    "hudochenkov/sshpass"
    "wouterdebie/repo"
    "hashicorp/tap"
    "jundot/omlx"
  ];
in
{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    enableRosetta = true; # Also install under the Intel prefix for Rosetta 2
    inherit user;

    # homebrew-core/cask are intentionally NOT pinned as taps: Homebrew uses the JSON API for them,
    # and pinned store taps are read-only (no .git), which breaks `brew update`/`brew upgrade`.
    taps = { };
    mutableTaps = true; # so `brew update` works as the user

    # Note: trust entries are _not_ removed when dropped here; use `brew untrust`.
    trust.taps = trustedTaps;
  };

  homebrew = {
    enable = true;
    prefix = "/opt/homebrew";

    # Rebuilds only reconcile the Brewfile (install/remove); upgrades are on demand via `brewup`.
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "zap";
      extraFlags = [ "--verbose" ];
    };

    taps = trustedTaps ++ [
      "djessup/clpsr"
      "sapireli/airprint_bridge"
      "incoai/tap"
      "aubepkg/tap"
    ];

    brews = [
      "djessup/clpsr/clpsr" # cidr collapser
      "sapireli/airprint_bridge/airprint-bridge" # AirPrint bridge for non-AirPrint printers
      "cloudflare-wrangler"
      "moon"
      "aubepkg/tap/aube"
      "incoai/tap/splash"
    ];
  };

  environment = {
    systemPath = [ "/opt/homebrew/bin" ];
    variables.HOMEBREW_NO_AUTO_UPDATE = "1";
    # Update/upgrade Homebrew on demand, as the user, without a darwin-rebuild
    shellAliases.brewup = "brew update && brew upgrade --greedy";
  };
}
