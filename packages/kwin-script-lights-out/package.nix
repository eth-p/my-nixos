{
  lib,
  gitUpdater,
  fetchFromGitHub,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  pname = "kwin-script-lights-out";
  version = "1.0";

  outputs = [
    "out"
  ];

  src = fetchFromGitHub {
    owner = "Brunight";
    repo = "lights-out";
    rev = "v1.0";
    sha256 = "sha256-zIoxZJmu6RvINeOWtLj5xzT6DFmXMtJiXIPxa5ysi6Q=";
  };

  installPhase = ''
    runHook preInstall

    outDir=$out/share/kwin/scripts/lightsout

    mkdir -p "$outDir"
    cp $src/package/metadata.json $outDir/metadata.json
    cp -r $src/package/contents $outDir/contents

    runHook postInstall
  '';

  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    description = ''
      Turn off individual screens by covering them with black, without disconnecting them.
    '';
    homepage = "https://github.com/Brunight/lights-out/";
    license = with lib.licenses; [
      gpl3Plus
    ];
    maintainers = [
      # lib.maintainers.eth-p
    ];
    platforms = lib.platforms.linux;
  };
}
