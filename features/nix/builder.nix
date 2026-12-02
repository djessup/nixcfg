# Linux builder VM (for building aarch64-linux/x86_64-linux derivations on the Mac).
# May need `nix run nixpkgs#darwin.linux-builder` first if the build fails, or after a rebuild to
# set up the ssh keys.
{
  nix.linux-builder = {
    enable = true;
    ephemeral = true;
    config.virtualisation = {
      darwin-builder = {
        diskSize = 40 * 1024; # 40 GB
        memorySize = 8 * 1024; # 8 GB
      };
      cores = 6;
    };
  };
}
