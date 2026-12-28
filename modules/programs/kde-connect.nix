# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# KDE Connect configuration.
# ==============================================================================
{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkMerge;
  cfg = config.my-nixos.programs.kde-connect;
in
{
  options.my-nixos.programs.kde-connect = {
    enable = lib.mkEnableOption "install KDE Connect";
  };

  config = lib.mkIf cfg.enable (mkMerge [

    {
      programs.kdeconnect.enable = true;
    }

  ]);
}
