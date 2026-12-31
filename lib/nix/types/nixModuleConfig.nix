# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Nix option type capturing the module config DSL.
# ==============================================================================
{ lib, ... }:
let

  # Dispatch table for normalizing Nix module wrapper types (keyed by `_type`).
  taggedHandlers = {
    "if" = args: node: if node.condition then normalizeValue args node.content else lib.mkMerge [ ];
    "merge" = args: node: lib.mkMerge (map (normalizeValue args) node.contents);
    "override" = args: node: node // { content = normalizeValue args node.content; };
    "order" = args: node: node // { content = normalizeValue args node.content; };
  };

  # loadModule :: attrset -> (path | (attrset -> a) | a) -> a
  # Loads a module and evalutes it if it's a function.
  loadModule =
    args: mod:
    let
      imported = if builtins.isPath mod then import mod else mod;
    in
    if lib.isFunction imported then imported args else imported;

  # isFalseIf :: any -> bool
  # Checks whether a `lib.mkIf` wrapper evaluates to false.
  isFalseIf = v: builtins.isAttrs v && (v._type or null) == "if" && !v.condition;

  # normalizeAttrs :: attrset -> attrset -> attrset
  #
  # Recursively normalizes a module attrset, stripping `mkIf false` values and
  # flattening any imports into a `lib.mkMerge`.
  normalizeAttrs =
    args: attrs:
    let
      imports = attrs.imports or [ ];
      localAttrs = removeAttrs attrs [ "imports" ];
      validLocal = lib.filterAttrs (_: v: !isFalseIf v) localAttrs;
      normalizedLocal = builtins.mapAttrs (_: normalizeValue args) validLocal;
    in
    if imports == [ ] then
      normalizedLocal
    else
      lib.mkMerge (
        (map (normalizeValue args) imports) ++ lib.optional (normalizedLocal != { }) normalizedLocal
      );

  # normalizeValue :: attrset -> any -> any
  # Normalizes any kind of value.
  normalizeValue =
    args: val:
    let
      tag = val._type or null;
    in
    if builtins.isAttrs val && tag != null && taggedHandlers ? ${tag} then
      taggedHandlers.${tag} args val
    else if builtins.isAttrs val && !lib.isDerivation val then
      normalizeAttrs args val
    else if builtins.isList val then
      map (normalizeValue args) (builtins.filter (v: !isFalseIf v) val)
    else
      val;

  # normalizeModule :: attrset -> any -> any
  # Loads and normalizes a module entry point.
  normalizeModule = args: mod: normalizeValue args (loadModule args mod);

  nixModuleConfigWith =
    {
      moduleArgs,
    }:
    lib.mkOptionType {
      name = "nix module config";
      description = "module config serializable to Nix code";
      check = x: builtins.isAttrs x || lib.isFunction x || builtins.isPath x;
      merge =
        _loc: defs:
        let
          normalized = map (def: normalizeModule moduleArgs def.value) defs;
        in
        (
          if normalized == [ ] then
            { }
          else if builtins.length normalized == 1 then
            builtins.head normalized
          else
            lib.mkMerge normalized
        );
    };
in
{
  inherit nixModuleConfigWith;
  nixModuleConfig = nixModuleConfigWith { moduleArgs = { }; };
}
