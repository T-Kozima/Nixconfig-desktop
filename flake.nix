{
  description = "Chrono's NixOS Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      mkHost = { hostPath, system ? "x86_64-linux" }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            hostPath
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.chronotokei = import ./home/home.nix;
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        # 現在のデスクトップPC
        nixos = mkHost {
          hostPath = ./hosts/nixos/default.nix;
        };

        # ThinkPad E14 Gen 8 (Ryzen AI 7 345 / JIS / Win デュアルブート)
        thinkpad-e14 = mkHost {
          hostPath = ./hosts/thinkpad-e14/default.nix;
        };
      };
    };
}
