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
  cfg = config.my-nixos.desktop.wayland;
in
{
  options.my-nixos.desktop.wayland = {
    enable = lib.mkEnableOption "enable wayland support";
  };

  config = mkIf cfg.enable (mkMerge [

    # Install wayland-related packages.
    {
      services.displayManager.sddm.wayland.enable = true;
      environment.systemPackages = with pkgs; [
        wayland-utils
        wl-clipboard
      ];
    }

  ]);
}
