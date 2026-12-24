# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# This provides an overlay for all packages under this directory.
# ==============================================================================
final: prev: (import ./../packages) { inherit (prev) callPackage; }
