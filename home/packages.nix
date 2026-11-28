{ pkgs, ... }:
let
  randomWallpaper = pkgs.writeShellScriptBin "random-wallpaper" ''
    WALLPAPER_DIR="$HOME/dotfiles/wallpapers"
    if [ ! -d "$WALLPAPER_DIR" ] || [ -z "$(ls -A "$WALLPAPER_DIR")" ]; then
      exit 0
    fi

    SELECTED_IMG=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" \) | shuf -n 1)
    exec ${pkgs.wbg}/bin/wbg "$SELECTED_IMG"
  '';
in
{
  home.packages = with pkgs; [
    # デスクトップ・Wayland ユーティリティ
    brightnessctl
    hyprpicker
    pamixer
    playerctl
    quickshell
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qtwayland
    randomWallpaper
    swaylock
    wbg

    # ファイルマネージャ
    file-roller
    thunar
    thunar-archive-plugin
    thunar-volman
    tumbler

    # アプリケーション
    bitwarden-desktop
    floorp-bin
    obsidian
    pinentry-gnome3
    rbw
    rofi-rbw-wayland
    zed-editor

    # Git / Nix / CLI ツール
    comma
    fastfetch
    ghq
    git
    lazygit
    ncdu
    nh
    nix-output-monitor
    nix-tree
  ];
}
