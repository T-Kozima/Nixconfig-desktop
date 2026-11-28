{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../common/default.nix
    ./kanshi.nix
  ];

  networking.hostName = "nixos";

  # このデスクトップ固有の Bluetooth (MediaTek MT7922 13d3:3614) パッチ
  boot.kernelPatches = [
    {
      name = "btusb-add-13d3-3614-mt7922";
      patch = ./btusb-mt7922-3614.patch;
    }
  ];
}
