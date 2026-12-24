# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Discord configuration.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkMerge;
  cfg = config.my-nixos.programs.discord;
in
{
  options.my-nixos.programs.discord = {
    enable = lib.mkEnableOption "install Discord";
  };

  config = lib.mkIf cfg.enable (mkMerge [

    {
      nixpkgs.config.allowUnfreePackages = [
        "discord"
        "discord-unwrapped"
      ];

      environment.systemPackages = [
        pkgs.discord
      ];
    }

  ]);
}
