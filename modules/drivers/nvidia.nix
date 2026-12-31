# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Drivers for NVIDIA GPUs.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my-nixos.drivers.nvidia;
  nvidiaDrivers = pkgs.linuxNvidiaPackagesFor config.boot.kernelPackages;
in
{

  options.my-nixos.drivers.nvidia = {
    enable = lib.mkEnableOption "install NVIDIA drivers";
    package = lib.mkOption {
      type = lib.types.oneOf [
        lib.types.str
        lib.types.package
      ];
      default = config.boot.kernelPackages.nvidiaPackages.latest;
      description = "the NVIDIA kernel packages";
      example = lib.literalExpression ''
        # A pinned Nvidia driver from the my-nixos overlay.
        "nvidia_615"

        # An instantiated package.
        config.boot.kernelPackages.nvidiaPackages.production
      '';
    };

    useOpenKernelDrivers = lib.mkEnableOption "use open-source kernel drivers" // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [

      # Enable NVIDIA GPU drivers.
      {
        nixpkgs.config.allowUnfreePackages = [
          "nvidia-x11"
          "nvidia-settings"
        ];

        hardware.nvidia = {
          open = cfg.useOpenKernelDrivers;

          modesetting.enable = true;
          nvidiaSettings = true;

          package = if lib.isString cfg.package then nvidiaDrivers.${cfg.package} else cfg.package;
        };

        # Required, even if not using X11.
        services.xserver.videoDrivers = [ "nvidia" ];
      }

      # Allow Plymouth to take over ASAP.
      (lib.mkIf (!config.my-nixos.boot.verbose) {
        boot.initrd.availableKernelModules = [
          "nvidia"
          "nvidia_drm"
          "nvidia_uvm"
          "nvidia_modeset"
        ];
      })

    ]
  );
}
