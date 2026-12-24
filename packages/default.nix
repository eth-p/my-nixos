# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Provides all the packages under this directory.
# ==============================================================================
{
  callPackage,
}:
{
  gpu-screen-recorder = callPackage ./gpu-screen-recorder/package.nix { };
  gpu-screen-recorder-ui = callPackage ./gpu-screen-recorder-ui/package.nix { };
  gpu-screen-recorder-notification = callPackage ./gpu-screen-recorder-notification/package.nix { };
  vinyl-theme = callPackage ./vinyl-theme/package.nix { };
}
