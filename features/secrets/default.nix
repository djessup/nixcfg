# Secrets backend (sops-nix + age). Individual secrets are declared by the feature that uses them,
# via `local.secrets.<name>` (see modules/darwin/secrets.nix).
{
  config,
  inputs,
  user,
  ...
}:
{
  imports = [ inputs.sops-nix.darwinModules.sops ];

  sops = {
    defaultSopsFile = "${inputs.nix-secrets}/secrets.yaml";
    age.keyFile = "${config.users.users.${user}.home}/.config/sops/age/keys.txt";
  };
}
