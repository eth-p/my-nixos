# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Nix module type to capture and re-emit nix module config.
# ==============================================================================
{ nixpkgs, ... }:
let
  lib = nixpkgs.lib;

  # ---------------------------------------------------------------------------
  # Nix Module AST Normalization:
  # ---------------------------------------------------------------------------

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

  # ---------------------------------------------------------------------------
  # Nix Module AST Printing:
  # ---------------------------------------------------------------------------

  # Dispatch table for rendering Nix modules.
  typeRenderers = {
    "set" = renderAttrs;
    "list" = renderList;
    "string" = _: builtins.toJSON;
    "int" = _: builtins.toJSON;
    "float" = _: builtins.toJSON;
    "bool" = _: builtins.toJSON;
    "null" = _: builtins.toJSON;
    "path" = _: toString;

    "lib.merge" = renderMerge;
    "lib.override" = renderOverride;
    "lib.order" = renderOrder;
  };

  # indentBlock :: str -> [str] -> str
  # Prepends the indent string and two spaces to each line in the given list.
  indentBlock =
    indent: lines: builtins.concatStringsSep "\n" (map (line: "${indent}  ${line}") lines);

  # renderOverride :: str -> { priority :: int, content :: any, ... } -> str
  # Renders a `mkOverride` (or `mkDefault`/`mkForce`) node.
  renderOverride =
    indent:
    { priority, content, ... }:
    let
      fn =
        if priority == 1000 then
          "lib.mkDefault"
        else if priority == 50 then
          "lib.mkForce"
        else
          "lib.mkOverride ${toString priority}";
    in
    "(${fn} ${toNix indent content})";

  # renderOrder :: str -> { order :: int, content :: any, ... } -> str
  # Renders a `mkOrder` (or `mkBefore`/`mkAfter`) node.
  renderOrder =
    indent:
    { priority, content, ... }:
    let
      fn =
        if priority == 500 then
          "lib.mkBefore"
        else if priority == 1500 then
          "lib.mkAfter"
        else
          "lib.mkOrder ${toString priority}";
    in
    "(${fn} ${toNix indent content})";

  # renderMerge :: str -> { contents :: [any], ... } -> str
  # Renders a `mkMerge` node.
  renderMerge =
    indent:
    { contents, ... }:
    let
      nextIndent = indent + "  ";
      renderedItems = map (toNix nextIndent) contents;
    in
    "(lib.mkMerge [\n${indentBlock indent renderedItems}\n${indent}])";

  # renderAttrs :: str -> attrset -> str
  # Renders an attribute set, special-casing module wrappers.
  renderAttrs =
    indent: val:
    let
      tag = val._type or null;
      tagInTable = "lib.${tag}";
    in
    if tag != null && typeRenderers ? ${tagInTable} then
      typeRenderers.${tagInTable} indent val
    else
      renderAttrsUnwrapped indent val;

  # renderAttrsUnwrapped :: str -> attrset -> str
  # Renders an attribute set.
  renderAttrsUnwrapped =
    indent: attrs:
    if attrs == { } then
      "{ }"
    else
      let
        nextIndent = indent + "  ";
        formatPair = k: v: "${lib.strings.escapeNixIdentifier k} = ${toNix nextIndent v};";
        lines = lib.mapAttrsToList formatPair attrs;
      in
      "{\n${indentBlock indent lines}\n${indent}}";

  # renderList :: str -> [any] -> str
  # Renders a list.
  renderList =
    indent: list:
    if list == [ ] then
      "[ ]"
    else
      let
        nextIndent = indent + "  ";
        items = map (toNix nextIndent) list;
      in
      "[\n${indentBlock indent items}\n${indent}]";

  # toNix :: str -> any -> str
  # Renders normalized Nix module values as Nix code.
  toNix =
    indent: val:
    let
      nixType = builtins.typeOf val;
      renderer = typeRenderers.${nixType} or (throw "toNix: unsupported value type (${nixType})");
    in
    renderer indent val;

  # ---------------------------------------------------------------------------
  # Nix Module Config Option Type:
  # ---------------------------------------------------------------------------

  mkType =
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
    }
    // {
      toNix =
        {
          indent ? "",
        }:
        cfg: toNix indent cfg;
    };
in
{
  inherit mkType;
}
