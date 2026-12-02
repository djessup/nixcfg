# GitHub self-hosted runners (github-nix-ci). DISABLED: not imported by the host.
#
# To re-enable:
#   1. add the `github-nix-ci` and `agenix` inputs back to flake.nix (see the comment there)
#   2. add ../../features/github-runners to hosts/<host>/default.nix
# Setup guide: docs/github-nix-ci/github-runners-setup.md
{ config, inputs, ... }:
{
  imports = [
    inputs.github-nix-ci.darwinModules.default
    inputs.agenix.darwinModules.default # provides the `age.*` options github-nix-ci expects
  ];

  local.secrets = {
    github-runner-djessup-token = { };
    github-runner-jessup_adobe-token = { };
  };

  # Configure the _github-runner user with the correct home directory
  # This must match the existing user's home directory or nix-darwin will fail
  # users.users._github-runner.home = "/var/lib/github-runners";

  # Self-hosted GitHub runners using github-nix-ci
  services.github-nix-ci = {
    # We use SOPS for secrets; disable agenix scaffolding in this module
    age.secretsDir = null;

    # Personal repositories
    # Add your personal repositories here with the number of runners you want
    personalRunners = {
      # Example configuration with explicit SOPS token file paths
      "djessup/speakr" = {
        num = 1;
        tokenFile = config.sops.secrets."github-runner-djessup-token".path;
      };
      "jessup_adobe/vscode-dispatcher-syntax" = {
        num = 1;
        tokenFile = config.sops.secrets."github-runner-jessup_adobe-token".path;
      };
    };

    # Organization repositories
    # Add organizations here - runners will be available to all repos in the org
    orgRunners = {
      # Example configuration with explicit SOPS token file path
      "jessup_adobe" = {
        num = 2;
        tokenFile = config.sops.secrets."github-runner-jessup_adobe-token".path;
      };
    };

    # Token configuration using SOPS secrets
    # The tokens will be automatically picked up from SOPS secrets
    # based on the naming convention: github-runner-<name>-token
    # where <name> is the username or organization name

    # Additional runner configuration can be provided via runnerSettings if needed, e.g.:
    # runnerSettings.extraPackages = [ ];
  };
}
