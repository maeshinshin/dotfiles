{
  self,
  lib,
  pkgs,
  config,
  inputs,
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
      system.configurationRevision = self.rev or self.dirtyRev or null;
      system.primaryUser = username;

      networking = {
        inherit hostName;
        localHostName = hostName;
        computerName = hostName;
      };

      users.knownUsers = [ username ];
      users.users.${username} = {
        name = username;
        home = "/Users/${username}";
        uid = hostConfig.user.uid;
        shell = resolve hostConfig.user.shell;
      };

      nix-homebrew = {
        enable = true;
        user = username;
        taps = {
          "homebrew/homebrew-core" = inputs.homebrew-core;
          "homebrew/homebrew-cask" = inputs.homebrew-cask;
        };
        mutableTaps = false;
      };

      homebrew = {
        enable = true;
        taps = builtins.attrNames config.nix-homebrew.taps;
        brews = get [ "brew" "brews" ] [ ];
        casks = get [ "brew" "casks" ] [ ];
      };

      environment.systemPackages = map toPkg (get [ "system" "packages" ] [ ]);
    }
    (resolve (get [ "system" "settings" ] { }))
  ];
}
