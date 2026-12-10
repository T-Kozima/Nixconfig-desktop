{ config, inputs, lib, pkgs, ... }:
let
  pkgsAntigravity = import inputs.nixpkgs-antigravity {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ../common/default.nix
    ../../modules/nixos/laptop.nix
    ./kanshi.nix
  ];

  networking.hostName = "thinkpad-e14";

  # AMD Ryzen AI 7 345 (Krackan Point) 向け設定
  boot.kernelModules = [ "kvm-amd" ];
  boot.initrd.kernelModules = [ "amdgpu" ];
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
 
  boot.kernelPackages = pkgs.linuxPackages_latest;

  services.xserver.videoDrivers = ["amdgpu"];
  hardware.enableRedistributableFirmware = true;

  # Windows デュアルブート時の時刻ズレ (9時間) 対策
  # ※ Windows 側で RealTimeIsUniversal=1 を設定する場合は false に戻す
  time.hardwareClockInLocalTime = true;

  # ThinkPad 専用パッケージ（Antigravity IDE・FHS 環境版、最新 nixpkgs から取得）
  # ※ 1024x1024 は hicolor/index.theme の探索対象外のため 512x512 へもリンクしてランチャーで認識させる
  environment.systemPackages = [
    pkgsAntigravity.antigravity-ide-fhs
    (pkgs.runCommand "antigravity-ide-icon-fix" { } ''
      mkdir -p $out/share/icons/hicolor/512x512/apps
      ln -s ${pkgsAntigravity.antigravity-ide-fhs}/share/icons/hicolor/1024x1024/apps/antigravity-ide.png \
        $out/share/icons/hicolor/512x512/apps/antigravity-ide.png
    '')
  ];

  # 同一 SSD で Windows と同じ EFI パーティション (/boot) を共有していれば、
  # systemd-boot が Windows Boot Manager を自動検出します。
  # 将来 2 枚目の SSD へ NixOS を移行する際は、hardware-configuration.nix を再生成して
  # 差し替えてください。
}
