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

    package = lib.mkOption {
      type = lib.types.package;
      description = "The package for gpu-screen-recorder.";
      default = pkgs.gpu-screen-recorder;
    };

    ui = {
      enable = lib.mkEnableOption "install a UI for gpu-screen-recorder" // {
        default = true;
      };

      package = lib.mkOption {
        type = lib.types.package;
        description = "The UI package for gpu-screen-recorder.";
        default = pkgs.gpu-screen-recorder-ui;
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
        package = cfg.package;
      };
    }

    (mkIf cfg.ui.enable {
      programs.gpu-screen-recorder = {
        ui.enable = true;
        ui.package = cfg.ui.package;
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
          ExecStart = cfg.ui.package + "/bin/" + cfg.ui.package.meta.mainProgram;
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    })

  ]);
}
