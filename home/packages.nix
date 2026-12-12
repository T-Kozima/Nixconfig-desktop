{ inputs, pkgs, config, ... }:
let
  geminiPwaIcon = pkgs.runCommand "gemini-pwa-icon" { } ''
    mkdir -p $out/share/icons/hicolor/scalable/apps
    cp ${./icons/gemini.svg} $out/share/icons/hicolor/scalable/apps/gemini-pwa.svg
  '';

  # LibreOffice Impress の Wayland (Niri) 環境でのスライド切替デッドロック（GTK3 0% CPU フリーズ）対策
  # - libreoffice-qt6-fresh + SAL_USE_VCLPLUGIN=qt6: GTK3 Wayland バックエンドを避けてネイティブ Qt6 Wayland を使用
  # - SAL_DISABLESKIA=1 / SAL_DISABLE_OPENCL=1: Skia/Vulkan・OpenCL 起因の描画フリーズも回避
  libreofficeWrapped = pkgs.symlinkJoin {
    name = "libreoffice-qt6-fresh-wrapped";
    paths = [ pkgs.libreoffice-qt6-fresh ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      if [ -L "$out/bin" ]; then
        binTarget="$(readlink -f "$out/bin")"
        rm "$out/bin"
        mkdir -p "$out/bin"
        for f in "$binTarget"/*; do
          ln -s "$f" "$out/bin/$(basename "$f")"
        done
      fi
      for bin in "$out"/bin/*; do
        if [ -e "$bin" ] && [ ! -d "$bin" ] && [ -x "$bin" ]; then
          wrapProgram "$bin" \
            --set SAL_USE_VCLPLUGIN qt6 \
            --set SAL_DISABLESKIA 1 \
            --set SAL_DISABLE_OPENCL 1
        fi
      done

      if [ -L "$out/share" ]; then
        shareTarget="$(readlink -f "$out/share")"
        rm "$out/share"
        mkdir -p "$out/share"
        for f in "$shareTarget"/*; do
          ln -s "$f" "$out/share/$(basename "$f")"
        done
      fi
      if [ -L "$out/share/applications" ]; then
        appsTarget="$(readlink -f "$out/share/applications")"
        rm "$out/share/applications"
        mkdir -p "$out/share/applications"
        for f in "$appsTarget"/*; do
          cp -L "$f" "$out/share/applications/$(basename "$f")"
          chmod 644 "$out/share/applications/$(basename "$f")"
        done
      fi
      if [ -d "$out/share/applications" ]; then
        for desktop in "$out"/share/applications/*.desktop; do
          [ -e "$desktop" ] || continue
          if [ -L "$desktop" ]; then
            target="$(readlink -f "$desktop")"
            rm "$desktop"
            cp "$target" "$desktop"
            chmod 644 "$desktop"
          fi
          substituteInPlace "$desktop" \
            --replace-quiet "${pkgs.libreoffice-qt6-fresh}" "$out"
        done
      fi
    '';
  };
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
    libreofficeWrapped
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
