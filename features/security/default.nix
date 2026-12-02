# Encryption, signing and secrets tooling.
{ pkgs, user, ... }:
{
  programs.gnupg.agent.enable = true;

  local.secrets.bws-cli-access-token.env = "BWS_ACCESS_TOKEN";

  home-manager.users.${user}.home.packages = with pkgs; [
    age
    bws # Bitwarden Secrets Manager CLI
    mkcert # Local development CA
    pinentry_mac # PIN entry for GPG
    rops # SOPS in Rust
    sops
  ];

  homebrew.brews = [
    "step" # smallstep certificates CLI
    "trivy" # Vulnerability scanner
  ];
}
