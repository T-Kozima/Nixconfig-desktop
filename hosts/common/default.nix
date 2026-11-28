{ lib, pkgs, ... }:
{
  imports = [
    ../../modules/nixos/nix.nix
    ../../modules/nixos/docker.nix
    ../../modules/nixos/i18n.nix
    ../../modules/nixos/bluetooth.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/packages.nix
  ];

  # ブートローダー設定 (systemd-boot)
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  boot.loader.efi.canTouchEfiVariables = true;

  # カーネル・ファームウェア共通設定
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  hardware.enableRedistributableFirmware = true;
  hardware.firmware = [ pkgs.linux-firmware ];

  # ユーザー設定
  users.users.chronotokei = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" "bluetooth" "networkmanager" "audio" "video" ];
    shell = pkgs.fish;
  };

  users.users.kojimatakumi = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ];
  };

  programs.fish.enable = true;

  # キーボード配列 (JIS 共通)
  services.xserver = {
    enable = true;
    xkb = {
      layout = "jp";
      model = "jp106";
    };
  };
  console.useXkbConfig = true;

  system.stateVersion = "26.05";
}
