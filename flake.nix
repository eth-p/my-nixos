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
      url = "github:xddxdd/nix-cachyos-kernel/release";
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
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    { self, nixpkgs, ... }:
    {

      # lib provides reusable library functions.
      lib = (import ./lib/nix) {
        inherit (nixpkgs) lib;
        self-flake = self;
      };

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
            externalPackages
            packages
          ]
        );

        nvidia = (import ./overlays/nvidia);
        packages = (import ./overlays/packages.nix);
        externalPackages = (
          final: prev:
          let
            system = prev.stdenv.hostPlatform.system;
          in
          {
            gamedownsights = self.inputs.gamedownsights.packages.${system}.gamedownsights;
            kde-kwin-effects-better-blur-dx =
              self.inputs.kwin-effects-better-blur-dx.packages.${system}.default;
          }
        );
      };

      # nixosModules provides NixOS modules.
      nixosModules = {
        my-nixos = {
          imports = (import ./modules);
          _module.args = {
            my-nixos = self.lib.extend (
              final: prev: {
                inputs = self.inputs;
              }
            );
          };
        };
      };
    };
}
