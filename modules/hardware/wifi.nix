# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Wireless hardware configuration.
# https://nixos.wiki/wiki/Bluetooth
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkMerge;
  cfg = config.my-nixos.hardware.wifi;
in
{
  options.my-nixos.hardware.wifi = {
    regulatoryDomain = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "The regulatory domain for wireless broadcasting.";
    };
  };

  config = mkMerge [

    (lib.mkIf (cfg.regulatoryDomain != null) {
      hardware.wirelessRegulatoryDatabase = true;
      systemd.services.set-wireless-regulatory-domain = {
        description = "Set the global Wi-Fi regulatory domain";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-pre.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${lib.getExe pkgs.iw} reg set ${cfg.regulatoryDomain}";
        };
      };
    })

  ];
}
