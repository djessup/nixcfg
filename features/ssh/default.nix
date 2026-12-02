# SSH client config and keychain integration.
{ user, ... }:
{
  home-manager.users.${user}.imports = [ ./home.nix ];
}
