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

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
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

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
      home-manager,
      nix-homebrew,
      ...
    }:
    let
      lib = nixpkgs.lib;

      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];

      platformOf =
        file:
        let
          matches = lib.filter (m: m != null) (
            map (builtins.match ''platform:[[:space:]]*["']?([a-z0-9_-]+)["']?[[:space:]]*(#.*)?'') (
              lib.splitString "\n" (builtins.readFile file)
            )
          );
          platform = if matches == [ ] then null else builtins.head (builtins.head matches);
        in
        if lib.elem platform systems then
          platform
        else
          throw "${toString file}: top-level 'platform:' must be one of ${lib.concatStringsSep ", " systems}";

      hosts = map (
        f:
        let
          hostName = lib.removeSuffix ".yaml" f;
          file = ./hosts + "/${f}";
        in
        {
          inherit hostName file;
          system = platformOf file;
          hardware = ./hosts + "/${hostName}.hardware.nix";
        }
      ) (lib.filter (lib.hasSuffix ".yaml") (lib.attrNames (builtins.readDir ./hosts)));

      hostArgs =
        h:
        let
          hostConfig = import ./lib/fromYAML.nix nixpkgs.legacyPackages.${h.system} h.file;
        in
        {
          inherit self inputs hostConfig;
          inherit (h) hostName;
          username = hostConfig.user.name;
        };

      homeManagerModule = args: {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          extraSpecialArgs = args;
          sharedModules = [ inputs.nix-index-database.homeModules.nix-index ];
          users.${args.username} = ./modules/home.nix;
        };
      };

      mkDarwin =
        h:
        let
          args = hostArgs h;
        in
        nix-darwin.lib.darwinSystem {
          specialArgs = args;
          modules = [
            { nixpkgs.hostPlatform = h.system; }
            ./modules/darwin.nix
            nix-homebrew.darwinModules.nix-homebrew
            home-manager.darwinModules.home-manager
            (homeManagerModule args)
          ];
        };

      mkNixos =
        h:
        let
          args = hostArgs h;
        in
        nixpkgs.lib.nixosSystem {
          specialArgs = args;
          modules = [
            { nixpkgs.hostPlatform = h.system; }
            ./modules/nixos.nix
            home-manager.nixosModules.home-manager
            (homeManagerModule args)
          ]
          ++ lib.optional (builtins.pathExists h.hardware) h.hardware;
        };

      isDarwin = h: lib.hasSuffix "-darwin" h.system;

      toConfigurations =
        mk: pred: lib.listToAttrs (map (h: lib.nameValuePair h.hostName (mk h)) (lib.filter pred hosts));
    in
    {
      darwinConfigurations = toConfigurations mkDarwin isDarwin;

      nixosConfigurations = toConfigurations mkNixos (h: !isDarwin h);

      formatter = lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
