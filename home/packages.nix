{ inputs, pkgs, config,  ... }:
let
  storeWallpapersDir = "${../wallpapers}";

  randomWallpaper = pkgs.writeShellScriptBin "random-wallpaper" ''
    WALLPAPER_DIR="${storeWallpapersDir}"
    SELECTED_IMG=$(${pkgs.findutils}/bin/find -L "$WALLPAPER_DIR" -maxdepth 1 -type f \
      \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) \
      ! -name "tokyonight_macos.jpg" \
      | ${pkgs.coreutils}/bin/shuf -n 1)
    exec ${pkgs.wbg}/bin/wbg "$SELECTED_IMG"
  '';

  wallpaperSlideshow = pkgs.writeShellScriptBin "wallpaper-slideshow" ''
    WALLPAPER_DIR="${storeWallpapersDir}"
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
        ! -name "tokyonight_macos.jpg" \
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

  geminiPwaIcon = pkgs.runCommand "gemini-pwa-icon" { } ''
    mkdir -p $out/share/icons/hicolor/scalable/apps
    cp ${./icons/gemini.svg} $out/share/icons/hicolor/scalable/apps/gemini-pwa.svg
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
    geminiPwaIcon
  ];

  xdg.desktopEntries.gemini-pwa = {
      name = "Gemini";
      genericName = "AI Assistant";
      exec = "${pkgs.chromium}/bin/chromium --app=https://gemini.google.com --user-data-dir=${config.home.homeDirectory}/.local/share/gemini-pwa --class=gemini-pwa";
      icon = "gemini-pwa";
      terminal = false;
      categories = [ "Network" "WebBrowser" ];
      settings = {
        StartupWMClass = "gemini-pwa";
      };
    };
}
