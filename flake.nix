# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
{
  description = ''
    Flake containing NixOS modules used to configure my machines.
  '';

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
    };
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gamedownsights = {
      url = "github:eth-p/gamedownsights";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kwin-effects-better-blur-dx = {
      url = "github:xarblu/kwin-effects-better-blur-dx";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    artcraft = {
      url = "github:ipeglin/artcraft-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    {

      # lib provides reusable library functions.
      lib = (import ./lib/nix) (
        {
          lib = nixpkgs.lib;
          my-nixos = self;
        }
        // inputs
      );

      # packages evaluates ./packages/overlay.nix, returning a package
      # derivation for each of the overlayed packages.
      packages =
        let
          forEachSystem = nixpkgs.lib.genAttrs systems;
          systems = [
            "x86_64-linux"
            "aarch64-linux"
          ];
        in
        forEachSystem (
          system:
          let
            pkgs = import nixpkgs {
              inherit system;
              overlays = [ self.overlays.packages ];
            };
          in
          nixpkgs.lib.attrsets.mapAttrs (name: value: pkgs."${name}") (self.overlays.packages pkgs pkgs)
        );

      # overlays provides nixpkgs overlays.
      overlays = {
        default = nixpkgs.lib.composeManyExtensions (
          with self.overlays;
          [
            nvidia
            externals
            packages
          ]
        );

        nvidia = (import ./overlays/nvidia);
        packages = (import ./overlays/packages.nix);
        externals = (
          prev: final:
          let
            system = prev.stdenv.hostPlatform.system;
          in
          rec {
            kde-kwin-effects-better-blur-dx-wayland =
              inputs.kwin-effects-better-blur-dx.packages.${system}.default;
            kde-kwin-effects-better-blur-dx-x11 = inputs.kwin-effects-better-blur-dx.packages.${system}.x11;
            kde-kwin-effects-forceblur-wayland = kde-kwin-effects-better-blur-dx-wayland;
            kde-kwin-effects-forceblur-x11 = kde-kwin-effects-better-blur-dx-x11;
          }
        );
      };

      # nixosModules provides NixOS modules.
      nixosModules = {
        my-nixos = {
          imports = (import ./modules);
        };
      };
    };
}
