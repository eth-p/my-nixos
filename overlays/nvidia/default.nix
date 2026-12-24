# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Overlay that adds pinned Nvidia driver versions.
# ==============================================================================
final: prev: {
  linuxNvidiaPackagesFor =
    linux:
    let
      createDriver =
        file:
        (import file) {
          lib = prev.lib;
          kernel = linux.kernel;
          nvidiaPackages = linux.nvidiaPackages;
        };
    in
    {
      nvidia_615 = linux.nvidiaPackages // (createDriver ./linux-nvidia-615.nix);
      nvidia_620 = linux.nvidiaPackages // (createDriver ./linux-nvidia-620.nix);
    };

  linuxKernel = prev.linuxKernel // {
    packagesFor =
      kernel:
      (prev.linuxKernel.packagesFor kernel).extend (
        kfinal: kprev: {
          nvidiaPackages = kprev.nvidiaPackages // (final.linuxNvidiaPackagesFor kprev);
        }
      );
  };
}
