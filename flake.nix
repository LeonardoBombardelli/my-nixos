{
  description = "This is my computer. It's here. In this folder.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Non-secret personal values (email, city, SSH host) kept out of the public repo.
    # After editing a file there, run `nix flake update private`.
    private = {
      url = "path:/home/lbbombardelli/nixos-private";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";

      mkHost =
        hostname:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };

          modules = [
            ./hosts/${hostname}/configuration.nix

            inputs.stylix.nixosModules.stylix
            inputs.agenix.nixosModules.default

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.lbbombardelli = {
                imports = [
                  ./modules/home/default.nix
                  ./hosts/${hostname}/home.nix
                  inputs.niri.homeModules.niri
                  inputs.nixcord.homeModules.nixcord
                ];
              };
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];
        };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosConfigurations = {
        haruspex = mkHost "haruspex";
        thaumaturge = mkHost "thaumaturge";
      };
    };
}
