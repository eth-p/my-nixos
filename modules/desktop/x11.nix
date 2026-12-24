# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Desktop environment configuration.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkMerge;
  cfg = config.my-nixos.desktop.x11;
in
{
  options.my-nixos.desktop.x11 = {
    enable = lib.mkEnableOption "enable native X11 support";
  };

  config = mkIf cfg.enable (mkMerge [

    # Enable X11 and install X11-related packages.
    {
      services.xserver.enable = true;
      environment.systemPackages = with pkgs; [
        xclip
      ];
    }

  ]);
}
