{
  self,
  lib,
  pkgs,
  username,
  hostName,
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
      assertions = [
        {
          assertion = !(hostConfig ? brew);
          message = "hosts/*/${hostName}.yaml: brew is not supported on NixOS";
        }
      ];

      system.configurationRevision = self.rev or self.dirtyRev or null;

      networking.hostName = hostName;

      users.users.${username} = {
        isNormalUser = true;
        home = "/home/${username}";
        uid = get [ "user" "uid" ] null;
        shell = resolve (get [ "user" "shell" ] { __pkg = "bashInteractive"; });
      };

      environment.systemPackages = map toPkg (get [ "system" "packages" ] [ ]);
    }
    (resolve (get [ "system" "settings" ] { }))
  ];
}
