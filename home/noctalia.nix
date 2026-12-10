{ inputs, lib, ... }:
let
  baseSettings = builtins.fromJSON (builtins.readFile ./noctalia/settings.json);
  wallpapersDir = "${../wallpapers/walls-catppuccin-mocha}";
in
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # カスタムモノクロカラースキームを Noctalia が自動検出できる場所へ配置
  xdg.configFile."noctalia/colorschemes/Monochrome-Slate/Monochrome-Slate.json".source =
    ./noctalia/colorschemes/Monochrome-Slate/Monochrome-Slate.json;

  # Noctalia Shell 本体パッケージは modules/nixos/desktop.nix 側で導入済みのため、
  # Home Manager 側では設定ファイル (~/.config/noctalia/settings.json) の管理のみ行う。
  programs.noctalia-shell = {
    enable = true;
    package = null;
    settings = lib.recursiveUpdate baseSettings {
      general = {
        avatarImage = "${wallpapersDir}/mage.jpg";
      };
      wallpaper = {
        directory = wallpapersDir;
      };
    };
  };
}
