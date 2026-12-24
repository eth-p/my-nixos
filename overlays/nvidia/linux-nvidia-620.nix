# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# The nvidia-620 driver.
# ==============================================================================
{
  lib,
  kernel,
  nvidiaPackages,
}:
let
  driver = nvidiaPackages.mkDriver {
    version = "620.85.02";
    sha256_64bit = "sha256-fk2KHmkMo9S5vVZQ0ZRQuGTvlw600Kizp038uEOV5TQ=";
    sha256_aarch64 = "sha256-h30YwEDEoCJG7wpY3zQ9xgajWTrbn8NCvEnm/Tb4vfI=";
    openSha256 = "sha256-pMAfJikevW482raBJdRBfqMwP9tJemA2znTVJRumPCo=";
    settingsSha256 = "sha256-FNI2CPrH4Bwde4lHH4jiR8veuZLkz9mzJqnYfRRkMws=";
    persistencedSha256 = "sha256-VpnStvOPKS7teaUY3enObBuDSaS4F1p71ZyXBV8T8as=";
    usePersistenced = true;
  };

  driverByKernel = {
    "7.3" = driver;
    "7.4" = driver;
  };
in
if driverByKernel ? "${lib.versions.majorMinor kernel.version}" then
  driverByKernel.${lib.versions.majorMinor kernel.version}
else
  throw "${driver.version} not supported on kernel ${kernel.version}"
