# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Custom library functions for the NixOS modules in this repo.
# ==============================================================================
{ lib, self-flake, ... }:
lib.makeExtensible (
  self-lib:
  let
    callLibs =
      file:
      import file {
        inherit
          self-flake
          self-lib
          lib
          ;
      };
  in
  {
    inherit callLibs;

    # Types.
    types = callLibs ./types;
    generators = callLibs ./generators;

    # Helpers.
    nixos = callLibs ./nixos.nix;
    inherit (self-lib.nixos)
      mkNixSystemWithInputs
      mkNixSystem
      ;

    # External.
    external = {
      inherit (self-flake.inputs)
        home-manager
        plasma-manager
        ;
    };
  }
)
