# GUI applications (nixpkgs, Homebrew casks and Mac App Store).
{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    iterm2
    keka # Archiver
    obsidian-export
    pkgsStable.jetbrains.idea
    pkgsStable.jetbrains.rust-rover
    pkgsStable.obsidian
    signal-cli
    slack
    sox # Sound processing
    vlc-bin
  ];

  homebrew = {
    brews = [ "mas" ]; # Mac App Store CLI
    casks = [ 
      "signal"
      "mangodisk"
    ];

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
}
