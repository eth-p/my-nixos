# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# KDE Plasma KWin effects configuration.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  my-nixos,
  ...
}:
let
  inherit (lib) mkIf mkMerge;
  cfg = config.my-nixos.desktop.plasma.effects;
  plasmaEnabled = config.my-nixos.desktop.plasma.enable;
in
{
  options.my-nixos.desktop.plasma.effects = {
    blur = {
      enable = lib.mkEnableOption "install better-blur-dx kwin effect" // {
        default = true;
      };

      windowClasses = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = "Window classes to apply backdrop blur to.";
      };
    };
  };

  config = mkIf plasmaEnabled (mkMerge [

    # Install Better Blur DX for better backdrop blurring.
    # https://github.com/xarblu/kwin-effects-better-blur-dx
    (mkIf cfg.blur.enable {
      environment.systemPackages = [
        pkgs.kde-kwin-effects-better-blur-dx
      ];

      my-nixos.desktop.plasma.settings.configFile = {
        kwinrc.Plugins.better_blur_dxEnabled = lib.mkDefault true;
        kwinrc.Effect-better-blur-dx.WindowClasses = lib.mkIf (cfg.blur.windowClasses != [ ]) (
          lib.mkDefault (lib.strings.concatStringsSep "\n" cfg.blur.windowClasses)
        );
      };
    })

  ]);
}
