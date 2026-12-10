{ inputs, pkgs, config,  ... }:
let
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
    satty
    swaylock
    wl-clipboard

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
