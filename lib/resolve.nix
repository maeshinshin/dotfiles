{ lib, pkgs }:
rec {
  toPkg = name: lib.getAttrFromPath (lib.splitString "." name) pkgs;
  resolve =
    v:
    if builtins.isAttrs v then
      if v ? __pkg then toPkg v.__pkg else builtins.mapAttrs (_: resolve) v
    else if builtins.isList v then
      map resolve v
    else
      v;
}
