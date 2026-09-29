{
  description = "Apo's terminal tools and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nvm = { url = "github:nvm-sh/nvm/v0.40.7"; flake = false; };
  };

  outputs = { self, nixpkgs, home-manager, nvm, ... }:
    let
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      mkHome = profile:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit (profile) system; };
          modules = [ self.homeManagerModules.default {
            home.username = profile.username;
            home.homeDirectory = profile.homeDirectory;
          } ] ++ profile.modules;
        };
    in {
      homeManagerModules.default = {
        imports = [ ./home.nix ./portable.nix ];
        _module.args.nvmSrc = nvm;
      };
      # Optional NixOS system module for nvm's upstream Linux Node binaries.
      nixosModules.nvm-compat = { programs.nix-ld.enable = true; };
      homeConfigurations = builtins.mapAttrs (_: mkHome) (import ./profiles.nix);
      devShells = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
            sets = import ./package-sets.nix { inherit pkgs; };
        in {
          default = pkgs.mkShell {
            packages = import ./packages.nix { inherit pkgs; };
            shellHook = import ./shell/nvm.nix { inherit pkgs; nvmSrc = nvm; };
          };
          documents = pkgs.mkShell { packages = sets.documents; };
          media = pkgs.mkShell { packages = sets.media; };
        });
    };
}
