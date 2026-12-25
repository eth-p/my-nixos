# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Extra installable themes.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkMerge mkDefault;
  cfgDesktop = config.my-nixos.desktop;
  cfg = config.my-nixos.desktop.themes;
in
{
  options.my-nixos.desktop.themes = {
    icons.papirus = lib.mkEnableOption "install the Papirus icon theme";
  };

  config = mkIf cfgDesktop.enable (mkMerge [

    (mkIf cfg.icons.papirus {
      environment.systemPackages = [
        pkgs.papirus-icon-theme
      ];
    })

  ]);
}
