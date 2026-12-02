# Host: Work MacBook Pro (M3 Max).
# A host is just identity + the list of features it opts in to.
# To disable a capability, remove it from `imports`.
{ ... }:
{
  imports = [
    ../../modules/darwin

    # Foundation
    ../../features/core
    ../../features/nix
    ../../features/secrets
    ../../features/macos
    ../../features/homebrew

    # Terminal & editing
    ../../features/shell
    ../../features/dev-environments
    ../../features/neovim
    ../../features/ssh
    ../../features/git

    # Capabilities
    ../../features/cloud
    ../../features/containers
    ../../features/languages
    ../../features/embedded
    ../../features/databases
    ../../features/networking
    ../../features/security
    ../../features/dev-tools
    ../../features/ai
    ../../features/adobe
    ../../features/apps

    # Ad-hoc packages added with the `nixstall` CLI
    ../../features/nixstall

    # Opt-in (disabled): ../../features/github-runners
  ];

  networking = {
    computerName = "Jessup's M3";
    hostName = "jessup-m3";
  };

  # IMPORTANT: Do not change unless you understand the implications (see `darwin-rebuild changelog`)
  system.stateVersion = 5;
}
