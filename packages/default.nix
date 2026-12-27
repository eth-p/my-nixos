# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Provides all the packages under this directory.
# ==============================================================================
{
  callPackage,
}:
{
  vinyl-theme = callPackage ./vinyl-theme/package.nix { };
  ethp-nixos-expire-generations = callPackage ./ethp-nixos-expire-generations/package.nix { };
  kwin-script-lights-out = callPackage ./kwin-script-lights-out/package.nix { };
}
