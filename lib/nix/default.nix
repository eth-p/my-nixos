# my-nixos | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# This references all nix files this directory.
# ==============================================================================
{ ... }@inputs:
let
  nixModuleConfig = import ./types/nix-module-config.nix inputs;
in
{
  types = {
    nixModuleConfigWith = nixModuleConfig.mkType;
  };

  gpus = (import ./gpus.nix) inputs;
  nixos = (import ./nixos.nix) inputs;
  webwrap = (import ./webwrap.nix) inputs;
  codegen-module = (import ./types/codegen-module.nix) inputs;
}
