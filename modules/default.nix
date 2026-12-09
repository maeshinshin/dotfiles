{ self, pkgs, username, ... }: {
  imports = [
    ./homebrew
    ./defaults
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
    primaryUser = username;
  };

  programs.bash.enable = true;


  users = {
    knownUsers = [ username ];
    users.${username} = {
      name = username;
      home = "/Users/${username}";
      uid = 501;
      shell = pkgs.bashInteractive;
    };
  };
}
