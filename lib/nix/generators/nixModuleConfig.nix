# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Generator for creating Nix code from a the Nix module config DSL.
# ==============================================================================
{ lib, ... }:
let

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
  # Renders normalized Nix module config as Nix code.
  toNix =
    indent: val:
    let
      nixType = builtins.typeOf val;
      renderer = typeRenderers.${nixType} or (throw "toNix: unsupported value type (${nixType})");
    in
    renderer indent val;
in
{
  nixModuleConfig =
    {
      indent,
    }:
    val: toNix indent (if lib.isList val then lib.mkMerge val else val);
}
