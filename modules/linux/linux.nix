# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Linux configuration.
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkMerge mkIf;
  cfg = config.my-nixos.linux;
in
{
  options.my-nixos.linux = {
    kernel = lib.mkOption {
      type = lib.types.oneOf [
        lib.types.attrs
        (lib.types.enum [
          "latest"
          "cachyos"
          "cachyos-zen4"
        ])
      ];
      default = "latest";
      description = "the Linux kernel package set to use";
      example = lib.literalExpression ''
        # A short name for a specific kernel.
        "cachyos"

        # A `linuxPackages` set.
        pkgs.linuxPackages_latest
      '';
    };

    quiet-consoles = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "suppress kernel messages on the specified TTYs";
      example = lib.literalExpression ''
        [ "tty2" "tty3" ]
      '';
    };
  };

  config = mkMerge [

    # Use a specific kernel package.
    (
      let
        kernels = {
          "latest" = pkgs.linuxPackages_latest;
          "cachyos" = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
          "cachyos-zen4" = pkgs.cachyosKernels.linuxPackages-cachyos-latest-zen4;
        };
      in
      {
        boot.kernelPackages = if lib.isString cfg.kernel then kernels."${cfg.kernel}" else cfg.kernel;
      }
    )

    # Install useful tools.
    {
      environment.systemPackages = with pkgs; [
        usbutils
        pciutils
        file
        pv
        killall
        smartmontools
        iotop
      ];
    }

    # In some configurations, kernel messages can end up on user ttys.
    # Create a oneshot service to suppress them on specific ttys automatically.
    (mkIf ((builtins.length cfg.quiet-consoles) > 0) {
      systemd.services.quiet-consoles = {
        description = "Suppress kernel messages on specific consoles";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = ''
            /bin/sh -c 'for tty in ${pkgs.lib.escapeShellArgs cfg.quiet-consoles}; do \
              if [ -e "/dev/$tty" ]; then \
                /run/current-system/sw/bin/setterm -msg off -term linux <"/dev/$tty" >"/dev/$tty"; \
              fi \
            done'
          '';
        };
      };
    })

  ];
}
