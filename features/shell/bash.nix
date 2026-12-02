{ lib, ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    initExtra =
      builtins.readFile ./source-secrets.sh
      + lib.replaceStrings [ "@shell@" ] [ "bash" ] (builtins.readFile ./extra-config.sh);
  };
}
