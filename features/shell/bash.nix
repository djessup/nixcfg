{ lib, ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    initExtra = ''
      # Load SOPS-managed secrets into environment
      if [ -r "$HOME/.config/sops/secrets-env.sh" ]; then
        . "$HOME/.config/sops/secrets-env.sh"
      fi
    ''
    + lib.replaceStrings [ "@shell@" ] [ "bash" ] (builtins.readFile ./extra-config.sh);
  };
}
