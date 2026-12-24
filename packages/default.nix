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
}
