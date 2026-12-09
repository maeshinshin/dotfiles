{
  description = "nix-darwin dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager, nix-homebrew, ... }:
  let
    mkDarwin = { hostDir, username ? "maeshin", system ? "aarch64-darwin" }:
      nix-darwin.lib.darwinSystem {
        specialArgs = { inherit self inputs username; };
          modules = [
            { nixpkgs.hostPlatform = system; }
            ./modules
            ./hosts/${hostDir}
            nix-homebrew.darwinModules.nix-homebrew
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit self inputs username; };
                users.${username} = import ./home;
              };
            }
          ];
      };
  in
  {
    # Build darwin flake using:
    darwinConfigurations = {
      # $ darwin-rebuild build --flake .#maeshins-MacBook-Air
      "maeshins-MacBook-Air" = mkDarwin {
          hostDir = "my-macbook-air";
      };
    };
  };
}
