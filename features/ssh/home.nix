{ config, lib, ... }:
let
  home = config.home.homeDirectory;

  # Keys loaded into the Apple Keychain at login
  keychainKeys = [
    "${home}/.ssh/id_rsa-2025-07-18"
    "${home}/.ssh/id_rsa-2025-10-16"
    "${home}/.ssh/id_ed25519_signing"
  ];
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # GitHub host aliases per identity live in features/git
    settings."*" = {
      AddKeysToAgent = "yes";
      Compression = true;
      UseKeychain = "yes";
    };
  };

  # Load SSH keys from the keychain at login
  launchd.agents.ssh-add-keychain = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/ssh-add"
        "--apple-use-keychain"
      ]
      ++ keychainKeys;
      RunAtLoad = true;
      KeepAlive = false;
      Label = "id.jessup.ssh-add-keychain";
    };
  };

  # ...and again on every activation, so a switch picks up new keys immediately
  home.activation.loadSSHKeys = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD /usr/bin/ssh-add --apple-use-keychain ${home}/.ssh/id_rsa-2025-07-18 2>/dev/null || true
    $DRY_RUN_CMD /usr/bin/ssh-add --apple-use-keychain ${home}/.ssh/id_ed25519_signing 2>/dev/null || true
  '';
}
