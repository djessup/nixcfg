# Reusable home-manager option modules (no configuration is applied by importing these).
{
  imports = [
    ./aws-key-rotation.nix
    ./dock
  ];
}
