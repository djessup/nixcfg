# macOS itself: system defaults, Touch ID for sudo, fonts, the Dock layout and macOS-only utilities.
{ pkgs, user, ... }:
{
  imports = [
    ./defaults.nix
    ./fonts.nix
    ./security.nix
  ];

  environment.pathsToLink = [ "/Applications" ];

  homebrew = {
    casks = [
      "font-monaspace"
      "monitorcontrol" # Brightness/volume controls for external monitors
      "raycast" # Launcher
      "unnaturalscrollwheels" # Natural scrolling on trackpad, regular on external mouse
      "xquartz" # X11 server
    ];
  };

  home-manager.users.${user} =
    { lib, ... }:
    {
      imports = [ ./dock.nix ];

      home.packages = with pkgs; [
        dockutil
        duti # Default app handlers
      ];

      # Apply system settings immediately, without requiring a reboot
      home.activation.activateSystemSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run \
            /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
      '';
    };
}
