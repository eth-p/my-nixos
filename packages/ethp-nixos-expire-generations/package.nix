{
  lib,
  python3Packages,
}:
python3Packages.buildPythonApplication {
  pname = "ethp-nixos-expire-generations";
  version = "0.1.0";
  pyproject = false;

  src = ./ethp-nixos-expire-generations.py;
  dontUnpack = true;

  installPhase = ''
    install -Dm755 $src $out/bin/ethp-nixos-expire-generations
  '';

  meta = {
    description = "A script to expire NixOS generations based on kernel version";
    license = with lib.licenses; [
      mit
    ];
    maintainers = [
      # lib.maintainers.eth-p
    ];
    platforms = lib.platforms.linux;
  };
}
