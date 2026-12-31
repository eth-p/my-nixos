# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Graphics hardware configuration.
# ==============================================================================
{
  config,
  lib,
  ...
}:
let
  cfg = config.my-nixos.hardware.graphics;
in
{
  options.my-nixos.hardware.graphics = {
    enable = lib.mkEnableOption "enable graphics stack";

    vendor.nvidia = lib.mkEnableOption "enable NVIDIA GPU support";
    vendor.amd = lib.mkEnableOption "enable AMD GPU support";
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [

      # Enable graphics support.
      {
        hardware.graphics.enable = true;
      }

      # Enable NVIDIA drivers.
      (lib.mkIf (cfg.vendor.nvidia) {
        my-nixos.drivers.nvidia = {
          enable = true;
          useOpenKernelDrivers = true;
        };
      })

    ]
  );
}
