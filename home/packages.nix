{ inputs, pkgs, config,  ... }:
let
  wallpapersSrc = ../wallpapers/walls-catppuccin-mocha;

  # モノクロ・ダーク系テーマに馴染む厳選壁紙コレクション（11枚）
  curatedWallpapersDir = pkgs.linkFarm "curated-dark-wallpapers" (
    map (name: {
      inherit name;
      path = "${wallpapersSrc}/${name}";
    }) [
      "dark-waves.jpg"
      "voxel-houses-monochrome.png"
      "3d-model.jpg"
      "ruins.jpg"
      "foggy-city.jpg"
      "dark-forest.jpg"
      "night-forest-path.png"
      "desolate-city.jpg"
      "desolate-city-2.jpg"
      "storm.jpg"
      "cold-alley.png"
    ]
  );

  randomWallpaper = pkgs.writeShellScriptBin "random-wallpaper" ''
    WALLPAPER_DIR="${curatedWallpapersDir}"
    SELECTED_IMG=$(${pkgs.findutils}/bin/find -L "$WALLPAPER_DIR" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.png" \) | ${pkgs.coreutils}/bin/shuf -n 1)
    exec ${pkgs.wbg}/bin/wbg "$SELECTED_IMG"
  '';

  wallpaperSlideshow = pkgs.writeShellScriptBin "wallpaper-slideshow" ''
    WALLPAPER_DIR="${curatedWallpapersDir}"
    INTERVAL=300

    # awww-daemon の起動完了を待つ（最大 10 秒）
    for _ in $(${pkgs.coreutils}/bin/seq 1 50); do
      if ${pkgs.awww}/bin/awww query >/dev/null 2>&1; then
        break
      fi
      ${pkgs.coreutils}/bin/sleep 0.2
    done

    while true; do
      SELECTED_IMG=$(${pkgs.findutils}/bin/find -L "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) \
        | ${pkgs.coreutils}/bin/shuf -n 1)

      if [ -n "$SELECTED_IMG" ]; then
        ${pkgs.awww}/bin/awww img "$SELECTED_IMG" \
          --transition-type fade \
          --transition-duration 1.5 \
          --transition-fps 60
      fi

      ${pkgs.coreutils}/bin/sleep "$INTERVAL"
    done
  '';
in
{
  home.packages = with pkgs; [
    # デスクトップ・Wayland ユーティリティ
    brightnessctl
    hyprpicker
    mpd
    pamixer
    pavucontrol
    playerctl
    quickshell
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qtwayland
    randomWallpaper
    satty
    swaylock
    wallpaperSlideshow
    wbg
    wl-clipboard

    # ファイルマネージャ
    file-roller
    thunar
    thunar-archive-plugin
    thunar-volman
    tumbler

    # ターミナル・ブラウザ・エディタ
    floorp-bin
    kitty
    tilix
    vscode.fhs
    zed-editor
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default

    # ビューア・メディア
    kdePackages.okular
    loupe
    mpv

    # ドキュメント・図表・研究
    drawio
    inkscape
    libreoffice-fresh
    pdfarranger
    zotero

    # アプリケーション・コミュニケーション
    # ※ bitwarden-desktop は Polkit ポリシーを展開するため modules/nixos/desktop.nix 側で導入
    obsidian
    pinentry-gnome3
    rbw
    rofi-rbw-wayland
    vesktop
    saber
    chromium
  ];

  xdg.desktopEntries.gemini-pwa = {
      name = "Gemini";
      genericName = "AI Assistant";
      exec = "${pkgs.chromium}/bin/chromium --app=https://gemini.google.com --user-data-dir=${config.home.homeDirectory}/.local/share/gemini-pwa --class=gemini-pwa";
      icon = "${./icons/gemini.svg}";
      terminal = false;
      categories = [ "Network" "WebBrowser" ];
      settings = {
        StartupWMClass = "gemini-pwa";
      };
    };
}
