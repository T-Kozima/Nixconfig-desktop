# ⚠️ プレースホルダファイルです
# ThinkPad E14 Gen 8 実機で NixOS をインストールする際に、
# `nixos-generate-config` が生成した hardware-configuration.nix で上書きしてください。
{ lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
