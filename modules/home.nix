{
  lib,
  pkgs,
  username,
  hostConfig,
  ...
}:
let
  inherit (import ../lib/resolve.nix { inherit lib pkgs; }) toPkg resolve;
  get = path: default: lib.attrByPath path default hostConfig;
in
{
  config = lib.mkMerge [
    {
      home.username = username;
      home.homeDirectory =
        if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${username}" else "/home/${username}";
      home.packages = map toPkg (get [ "home" "packages" ] [ ]);
    }
    (resolve (get [ "home" "settings" ] { }))
  ];
}
