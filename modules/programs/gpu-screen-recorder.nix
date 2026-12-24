# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# gpu-screen-recorder configuration.
#
# Wiki:     https://wiki.nixos.org/wiki/Gpu-screen-recorder
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkMerge mkIf;
  cfg = config.my-nixos.programs.gpu-screen-recorder;
in
{
  options.my-nixos.programs.gpu-screen-recorder = {
    enable = lib.mkEnableOption "install gpu-screen-recorder";

    ui = {
      enable = lib.mkEnableOption "install a UI for gpu-screen-recorder" // {
        default = true;
      };

      autostart = lib.mkOption {
        type = lib.types.bool;
        description = "start gpu-screen-recorder on login";
        default = true;
      };
    };
  };

  config = lib.mkIf cfg.enable (mkMerge [

    {
      programs.gpu-screen-recorder = {
        enable = true;
      };
    }

    (mkIf cfg.ui.enable {
      programs.gpu-screen-recorder = {
        ui.enable = true;
      };
    })

    # Add systemd user service for starting gpu-screen-recorder on login.
    (mkIf (cfg.ui.enable && cfg.ui.autostart) {
      systemd.user.services.gpu-screen-recorder = {
        enable = true;
        wantedBy = [ "graphical-session.target" ];
        description = "GPU Screen Recorder Overlay";
        serviceConfig = {
          Type = "simple";
          ExecStart = lib.getExe config.programs.gpu-screen-recorder.ui.package;
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    })

  ]);
}
