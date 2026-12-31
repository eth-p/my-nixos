# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Function to create a NixOS system with all the necessary overlays and NixOS
# modules included.
# ==============================================================================
{
  lib,
  self-flake,
  ...
}:
let
  # mkNixSystemWithInputs creates a `mkNixSystem` function, which sets up a
  # `nixpkgs.lib.nixosSystem` with the necessary modules and overlays
  # already included.
  mkNixSystemWithInputs =
    {
      my-nixos ? self-flake,
      artcraft ? my-nixos.inputs.artcraft,
      nix-cachyos-kernel ? my-nixos.inputs.nix-cachyos-kernel,
      lanzaboote ? my-nixos.inputs.lanzaboote,
    }:
    {
      hostname,
      stateVersion,
      modules,
    }:
    lib.nixosSystem {
      modules = modules ++ [
        {
          networking.hostName = hostname;
          system.stateVersion = stateVersion;

          nixpkgs.overlays = [
            my-nixos.overlays.default
            nix-cachyos-kernel.overlays.pinned
          ];
        }

        my-nixos.nixosModules.my-nixos
        lanzaboote.nixosModules.lanzaboote
        artcraft.nixosModules.default
      ];
    };
in
{
  inherit mkNixSystemWithInputs;
  mkNixSystem = mkNixSystemWithInputs { };
}
