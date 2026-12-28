# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# KDE Plasma desktop environment configuration.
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
  cfg = config.my-nixos.desktop.plasma;
in
{
  imports = [
    ./settings.nix
  ];

  options.my-nixos.desktop.plasma = {
    enable = lib.mkEnableOption "install KDE Plasma desktop environment";

    useVulkan = lib.mkEnableOption "use Vulkan for the compositing backend" // {
      default = true;
    };

    themes = {
      vinyl = lib.mkEnableOption "install the Vinyl theme";
    };

    kdeconnect = {
      enable = lib.mkEnableOption "install KDE Connect";
    };

    extensions = {
      lights-out = lib.mkEnableOption "install the lights-out kwin script";
      better-blur-dx = lib.mkEnableOption "install Better Blur DX kwin effect" // {
        default = true;
      };
    };
  };

  config = mkIf cfg.enable (mkMerge [
    {
      my-nixos.desktop.wayland.enable = true;

      # Install KDE Plasma.
      services.displayManager.plasma-login-manager.enable = true;
      services.desktopManager.plasma6.enable = true;

      # Install extra packages.
      environment.systemPackages = with pkgs; [
        kdePackages.discover
        kdePackages.filelight
        pinentry-qt

        vulkan-hdr-layer-kwin6
      ];

      programs.partition-manager.enable = true;
    }

    # Install Better Blur DX for better backdrop blurring.
    # https://github.com/xarblu/kwin-effects-better-blur-dx
    (mkIf cfg.extensions.better-blur-dx {
      environment.systemPackages = [
        pkgs.kde-kwin-effects-better-blur-dx
      ];
    })

    # Configure kwin to use Vulkan as the graphics API.
    # This may fix an issue with random white lines on Nvidia cards.
    (mkIf cfg.useVulkan {
      environment.etc."xdg/kwinrc".text = ''
        [Compositing]
        GraphicsApi=Vulkan
      '';
    })

    (mkIf cfg.themes.vinyl {
      environment.systemPackages = [
        pkgs.vinyl-theme
      ];
    })

    (mkIf cfg.kdeconnect.enable {
      programs.kdeconnect.enable = true;
    })

    (mkIf cfg.extensions.lights-out {
      environment.systemPackages = [
        pkgs.kwin-script-lights-out
      ];
    })

  ]);
}
