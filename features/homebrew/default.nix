# Homebrew (via nix-homebrew): installation, taps and the catch-all formula list.
# Formulae/casks that belong to a capability are declared by that feature (`homebrew.brews`/`casks`);
# only ungrouped formulae live here (`nixstall add --brew` appends to this list).
# !! Where possible, prefer nixpkgs over Homebrew for better portability. !!
{ inputs, user, ... }:
let
  # Taps whose formulae/casks are trusted without prompting.
  # Must also set `trusted = true` on `homebrew.taps`: `cleanup = "zap"` passes
  # `--force-cleanup` to `brew bundle`, which calls `Homebrew::Trust.replace!`
  # and overwrites `~/.homebrew/trust.json` with only the Brewfile's trusted entries.
  trustedTaps = [
    "aubepkg/tap"
    "djessup/clpsr"
    "gittower/tap"
    "hashicorp/tap"
    "hudochenkov/sshpass"
    "incoai/tap"
    "jundot/omlx"
    "localstack/tap"
    "sapireli/airprint_bridge"
    "steipete/tap"
    "turbot/tap"
    "wouterdebie/repo"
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

    taps =
      (map (name: {
        inherit name;
        trusted = true;
      }) trustedTaps)
      ++ [ 
        # Additional (untrusted) taps can be added here if needed
      ];

    brews = [
      "djessup/clpsr/clpsr" # cidr collapser
      "sapireli/airprint_bridge/airprint-bridge" # AirPrint bridge for non-AirPrint printers
      "cloudflare-wrangler"
      "moon"
      "aubepkg/tap/aube"
      "incoai/tap/splash"
      "turbot/tap/steampipe"
      "circleci"
      "pkgx"
      "go-task"
    ];
    casks = [
      "localstack/tap/lstk"
    ];
  };

  environment = {
    systemPath = [ "/opt/homebrew/bin" ];
    variables.HOMEBREW_NO_AUTO_UPDATE = "1";
    # Update/upgrade Homebrew on demand, as the user, without a darwin-rebuild
    shellAliases.brewup = "brew update && brew upgrade --greedy";
  };
}
