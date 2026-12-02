# Homebrew configuration
{
  user,
  ...
}: 
let 
  # List of additional taps used with Homebrew
  homebrewTaps = [
    "hudochenkov/sshpass"
    "wouterdebie/repo"
    "hashicorp/tap"
    "jundot/omlx"
    "OneAdobe/ams-homebrew"
  ];
in 
{
   # Use nix-homebrew to manage the homebrew installation
   nix-homebrew = {
    # Install Homebrew under the default prefix
    enable = true;

    # Apple Silicon Only: Also install Homebrew under the default Intel prefix for Rosetta 2
    enableRosetta = true;

    # User owning the Homebrew prefix
    user = user;

    # Enable if there is an existing non-Nix Homebrew installation we want to import
    # autoMigrate = true;
    trust = {
      formulae = [ ];
      casks = [ ];
      commands = [ ];
      taps = homebrewTaps;
    };
    # Optional: Enable fully-declarative tap management
    # With mutableTaps disabled, taps can no longer be added imperatively with `brew tap`.
    mutableTaps = true;
    # # Optional: Declarative tap management
    # taps = { };
  };

  # Let nix-darwin install Homebrew packages (brews), taps, casks, and Mac App Store (mas) apps.
  homebrew = {
    enable = true;

    # Use the Apple Silicon prefix for Homebrew instead of the Intel one
    prefix = "/opt/homebrew";
    
    # Rebuilds only reconcile the Brewfile (install/remove); upgrades are on demand via `brewup`.
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "zap";
      extraFlags = [ "--verbose" ];
    };

    # !! – Where possible, prefer nixpkgs packages over homebrew for better portability. - !!
    brews = [
      "oneadobe/ams-homebrew/amstool"
      "gittower/tap/git-flow-next"
      "jenv" # java version manager
      "mvnvm" # maven version manager
      "mas" # mac app store cli
      "nvm" # node version manager
      "tombi" # toml utils
      "hashicorp/tap/vault" # Hashicorp Vault
      "portaudio"
      "ffmpeg"
      "opus"
      "espeak-ng"
      "helm"
      "skopeo"
      "sccache"
      "djessup/clpsr/clpsr" # cidr collapser
      "sapireli/airprint_bridge/airprint-bridge" # AirPrint bridge for non-AirPrint printers
      "smimesign"
      "act"
      "steipete/tap/codexbar"
      "cloudflare-wrangler"
      "agent-browser"
      # "jundot/omlx/omlx" # OMLX inference engine (disabled due to version lag)
      "moon"
      "graphviz"
      "trivy"
      "openspec"
      "step"
      "aubepkg/tap/aube"
      "incoai/tap/splash"
    ];

    casks = [
      "block-goose" # Goose AI IDE
      "codex" # OpenAI Codex/ChatGPT CLI
      "docker-desktop" # Docker Desktop
      "signal" # Signal messaging
      "monitorcontrol" # Brightness and volume controls for external monitors.
      # "podman-desktop" # Podman Desktop
      # "ghidra" # Reverse engineering tool
      # "nordic-nrf-command-line-tools"
      # "nrf-connect"
      # "nrfutil"
      # "ubar" # Dock replacement
      "font-monaspace" # Monaspace font
      "okta-advanced-server-access"
      "raycast" # Productivity launcher
      "unnaturalscrollwheels" # Enable natural scrolling in the trackpad but regular scroll on an external mouse
      "xquartz" # X11 server
      "copilot-cli"
    ];

    taps = [
      "djessup/clpsr"
      "sapireli/airprint_bridge"
      "hudochenkov/sshpass"
      "wouterdebie/repo"
      "hashicorp/tap"
      "incoai/tap"
      "aubepkg/tap"
      "jundot/omlx"
      {
        name = "OneAdobe/ams-homebrew";
        clone_target = "git@github.com:OneAdobe/ams-homebrew.git";
        force_auto_update = true;
      }
    ];

    # Install apps from the Mac App Store
    masApps = {
      reMarkable = 1276493162;
      "The Unarchiver" = 425424353;
      Bitwarden = 1352778147;
      WhatsApp = 310633997;
      Xcode = 497799835;
      DaisyDisk = 411643860;
      OneDrive = 823766827;
      "Microsoft Outlook" = 985367838;
      "Microsoft Word" = 462054704;
      "Microsoft PowerPoint" = 462062816;
      "Microsoft Excel" = 462058435;
      "Microsoft OneNote" = 784801555;
      "Microsoft To Do" = 1274495053;
    };
  };

  # Update/upgrade Homebrew on demand, as the user, without a darwin-rebuild
  environment.shellAliases.brewup = "brew update && brew upgrade --greedy";
}
