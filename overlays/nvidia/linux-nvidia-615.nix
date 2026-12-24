# my-nixos | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# The nvidia-615 driver.
# ==============================================================================
{
  lib,
  kernel,
  nvidiaPackages,
}:
let
  driver = nvidiaPackages.mkDriver {
    version = "615.78.08";
    sha256_64bit = "sha256-Pj9t3cLudnoIGFMAr3vjyyhuznZpjS3eNSRZl4LQf/4=";
    sha256_aarch64 = "sha256-UHYBE1AYHoGgMfD9AS/jX+S+N8eCDWUft6qolK9Eejc=";
    openSha256 = "sha256-HBINiOjL0ZJLIAJeNIBYHBnwgUXtNwPPtnFpAI1YwF4=";
    settingsSha256 = "sha256-inDRpG02sdDgHmlqgu/DsgK8OFdOt1fZIYyXdhlGC/c=";
    persistencedSha256 = "sha256-RzeR6Ldct6MUxjnXRyThdh5Y3jjMehTVg85MtwuWNX4=";
    usePersistenced = true;
  };

  driverByKernel = {
    "7.1" = driver;
    "7.2" = driver;
    "7.3" = driver;
  };
in
if driverByKernel ? "${lib.versions.majorMinor kernel.version}" then
  driverByKernel.${lib.versions.majorMinor kernel.version}
else
  throw "${driver.version} not supported on kernel ${kernel.version}"
