{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    httpie # HTTP client
    ngrok # Secure tunneling
    sshpass # Non-interactive ssh password auth
    tailscale
    wget
  ];
}
