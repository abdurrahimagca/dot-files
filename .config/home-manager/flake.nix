{
  description = "Apo's terminal tools and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      systems = [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      mkHome = system: homeDirectory: extraModules:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system; };
          modules = [ ./home.nix {
            home.username = "apo";
            home.homeDirectory = homeDirectory;
          } ] ++ extraModules;
        };
    in {
      homeConfigurations.apo-mac = mkHome "aarch64-darwin" "/Users/apo" [ ./mac.nix ];
      devShells = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in { default = pkgs.mkShell { packages = import ./packages.nix { inherit pkgs; }; }; });
    };
}
