{
  description = "Apo's terminal tools and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nvm = { url = "github:nvm-sh/nvm/v0.40.7"; flake = false; };
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, nvm, zen-browser, ... }:
    let
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      mkHome = profile:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit (profile) system;
            # Vivaldi is the only requested package needing an unfree allowance.
            config.allowUnfreePredicate = package: nixpkgs.lib.getName package == "vivaldi";
          };
          modules = [ self.homeManagerModules.default {
            home.username = profile.username;
            home.homeDirectory = profile.homeDirectory;
          } ] ++ profile.modules;
        };
    in {
      homeManagerModules.default = {
        imports = [ ./home.nix ./portable.nix ];
        _module.args.nvmSrc = nvm;
        _module.args.zenBrowser = zen-browser;
      };
      # Optional NixOS system module for nvm's upstream Linux Node binaries.
      nixosModules.nvm-compat = { programs.nix-ld.enable = true; };
      # Optional system service; authentication stays local to each machine.
      nixosModules.tailscale = { services.tailscale.enable = true; };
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
