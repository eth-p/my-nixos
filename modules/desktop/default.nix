# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Desktop environment configuration.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  my-nixos,
  ...
}:
let
  inherit (lib) mkIf mkMerge mkDefault;
  cfg = config.my-nixos.desktop;
in
{
  imports = [ ./plasma.nix ];

  options.my-nixos.desktop = {
    enable = lib.mkEnableOption "use a graphical desktop environment";

    environment = lib.mkOption {
      type = lib.types.enum [ "plasma" ];
      default = "plasma";
      description = "the default desktop environment to use";
      example = "plasma";
    };
  };

  config =
    let
      wayland = lib.elem cfg.environment [ "plasma" ];
    in
    mkIf cfg.enable (mkMerge [

      # Enable Wayland and install wayland-related packages.
      (mkIf wayland {
        services.displayManager.sddm.wayland.enable = true;
        environment.systemPackages = with pkgs; [
          wayland-utils
          wl-clipboard
        ];
      })

      # Install X11-related packages.
      (mkIf (!wayland) {
        services.xserver.enable = true;
        environment.systemPackages = with pkgs; [
          xclip
        ];
      })

      # Use KDE Plasma as the default desktop environment.
      (mkIf (cfg.environment == "plasma") {
        my-nixos.desktop.plasma.enable = true;
      })

    ]);
}
