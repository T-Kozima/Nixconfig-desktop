{
  description = "Chrono's NixOS Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-antigravity.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # WSL 向け（hosts/wsl だけが使う。デスクトップ構成には影響しない）
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      mkHost =
        { hostPath
        , system ? "x86_64-linux"
        , user ? "chronotokei"
        , homePath ? ./home/home.nix
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            hostPath
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.backupFileExtension = "backup";
              home-manager.users.${user} = import homePath;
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

        # WSL 用。WSL 内の `uname -m` に合わせて選ぶ
        #   x86_64  -> .#wsl-x86_64
        #   aarch64 -> .#wsl-aarch64 (Snapdragon 搭載 PC など)
        wsl-x86_64 = mkHost {
          system = "x86_64-linux";
          hostPath = ./hosts/wsl/default.nix;
          user = "nixos";
          homePath = ./home/wsl.nix;
        };
        wsl-aarch64 = mkHost {
          system = "aarch64-linux";
          hostPath = ./hosts/wsl/default.nix;
          user = "nixos";
          homePath = ./home/wsl.nix;
        };
      };
    };
}
