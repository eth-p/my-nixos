# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Custom Nix module option types.
# ==============================================================================
{ self-lib, lib, ... }:
lib.makeExtensible (self: {
  inherit (self-lib.callLibs ./nixModuleConfig.nix)
    nixModuleConfig
    nixModuleConfigWith
    ;
})
