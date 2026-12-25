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
  imports = [
    ./plasma.nix
    ./themes.nix
    ./wayland.nix
    ./x11.nix
  ];

  options.my-nixos.desktop = {
    enable = lib.mkEnableOption "use a graphical desktop environment";

    default = lib.mkOption {
      type = lib.types.enum [ "plasma" ];
      default = "plasma";
      description = "the default desktop environment to use";
      example = "plasma";
    };
  };

  config = mkIf cfg.enable (mkMerge [

    # Use KDE Plasma as the default desktop environment.
    (mkIf (cfg.default == "plasma") {
      my-nixos.desktop.plasma.enable = true;
    })

  ]);
}
