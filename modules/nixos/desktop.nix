{ inputs, lib, pkgs, ... }:
let
  sddmTheme = (pkgs.sddm-astronaut.override {
    embeddedTheme = "astronaut";
    themeConfig = {
      Font = "IBM Plex Sans";
      FontSize = "12";
      RoundCorners = "8";
      HourFormat = "HH:mm";
      DateFormat = "ddd, MMM dd";

      Background = "Backgrounds/login.jpg";
      DimBackground = "0.25";
      DimBackgroundColor = "#101114";
      CropBackground = "true";

      HeaderTextColor = "#eceef2";
      DateTextColor = "#a6adb9";
      TimeTextColor = "#eceef2";

      FormBackgroundColor = "#16171a";
      BackgroundColor = "#101114";

      LoginFieldBackgroundColor = "#1a1c21";
      PasswordFieldBackgroundColor = "#1a1c21";
      LoginFieldTextColor = "#eceef2";
      PasswordFieldTextColor = "#eceef2";
      UserIconColor = "#a6adb9";
      PasswordIconColor = "#a6adb9";

      PlaceholderTextColor = "#6f7582";
      WarningColor = "#d9777f";

      LoginButtonTextColor = "#101114";
      LoginButtonBackgroundColor = "#e2e6ee";
      SystemButtonsIconsColor = "#cfd4dc";
      SessionButtonTextColor = "#cfd4dc";
      VirtualKeyboardButtonTextColor = "#cfd4dc";

      DropdownTextColor = "#eceef2";
      DropdownSelectedBackgroundColor = "#252830";
      DropdownBackgroundColor = "#16171a";

      HighlightTextColor = "#101114";
      HighlightBackgroundColor = "#e2e6ee";
      HighlightBorderColor = "#e2e6ee";

      HoverUserIconColor = "#e2e6ee";
      HoverPasswordIconColor = "#e2e6ee";
      HoverSystemButtonsIconsColor = "#ffffff";
      HoverSessionButtonTextColor = "#ffffff";
      HoverVirtualKeyboardButtonTextColor = "#ffffff";

      PartialBlur = "true";
      FullBlur = "false";
      BlurMax = "32";
      Blur = "1.5";
      HaveFormBackground = "true";
      FormPosition = "center";
      HideVirtualKeyboard = "true";
    };
  }).overrideAttrs (old: {
    installPhase = old.installPhase + ''
      chmod -R u+w $out/share/sddm/themes/sddm-astronaut-theme/Backgrounds
      cp ${../../wallpapers/esther-jiao-B3FyeM21GdA-unsplash.jpg} \
        $out/share/sddm/themes/sddm-astronaut-theme/Backgrounds/login.jpg
    '';
  });
in
{
  # Wayland / Niri セッション基盤
  programs.dconf.enable = true;
  programs.xwayland.enable = true;
  programs.niri.enable = true;

  # swaylock でロック解除できるように PAM を設定
  security.pam.services.swaylock = { };
  # SDDM ログイン時に gnome-keyring を自動アンロック（Electron アプリ等の鍵待ち防止）
  security.pam.services.sddm.enableGnomeKeyring = true;

  environment.sessionVariables = {
    XDG_CURRENT_DESKTOP = "niri";
    NIXOS_OZONE_WL = "1";
  };

  # XDG Desktop Portal
  # Niri 標準の gnome ポータル（画面共有等）を使いつつ、
  # FileChooser は Luciole（フォールバックに gtk）を使用する
  xdg.portal = {
    enable = true;
    extraPortals = [
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      niri = {
        default = lib.mkForce [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "luciole" "gtk" ];
      };
      common = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
      };
    };
  };

  # ディスプレイマネージャ (SDDM・Monochrome Slate カスタム sddm-astronaut)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
    theme = "sddm-astronaut-theme";
    package = pkgs.kdePackages.sddm;
    extraPackages = [
      sddmTheme
      pkgs.kdePackages.qtmultimedia
      pkgs.kdePackages.qtsvg
      pkgs.kdePackages.qtvirtualkeyboard
    ];
    settings = {
      Theme = {
        CursorTheme = "Bibata-Modern-Classic";
      };
    };
  };

  services.displayManager.sessionPackages = [
    (pkgs.runCommand "niri-session-desktop" {
      passthru.providedSessions = [ "niri" ];
    } ''
      mkdir -p $out/share/wayland-sessions
      cat > $out/share/wayland-sessions/niri.desktop << EOF
      [Desktop Entry]
      Name=Niri
      Comment=A scrollable-tiling Wayland compositor
      Exec=${pkgs.niri}/bin/niri-session
      Type=Application
      DesktopNames=niri
      EOF
    '')
  ];

  # フォント
  fonts.packages = with pkgs; [
    ibm-plex
    nerd-fonts.blex-mono
    biz-ud-gothic
    ipaexfont
    carlito
    liberation_ttf
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  fonts.fontconfig = {
    defaultFonts = {
      sansSerif = [ "IBM Plex Sans" "BIZ UDPGothic" "BIZ UDGothic" "Noto Sans CJK JP" "IPAexGothic" ];
      serif = [ "IBM Plex Serif" "IPAexMincho" "Noto Serif CJK JP" ];
      monospace = [ "BlexMono Nerd Font" "IBM Plex Mono" "BIZ UDGothic" "Noto Sans Mono CJK JP" ];
    };

    # Windows PowerPoint (.pptx) 等で使われる MS 日本語・欧文フォントの代替マッピング
    localConf = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <!-- ゴシック系 MS フォント -->
        <alias>
          <family>Meiryo</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>メイリオ</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>Meiryo UI</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>Yu Gothic</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>游ゴシック</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>Yu Gothic UI</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>YuGothic</family>
          <prefer><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family><family>IPAexGothic</family></prefer>
        </alias>
        <alias>
          <family>MS PGothic</family>
          <prefer><family>BIZ UDPGothic</family><family>IPAexGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>
        <alias>
          <family>ＭＳ Ｐゴシック</family>
          <prefer><family>BIZ UDPGothic</family><family>IPAexGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>
        <alias>
          <family>MS Gothic</family>
          <prefer><family>BIZ UDGothic</family><family>IPAexGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>
        <alias>
          <family>ＭＳ ゴシック</family>
          <prefer><family>BIZ UDGothic</family><family>IPAexGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>
        <alias>
          <family>MS UI Gothic</family>
          <prefer><family>BIZ UDPGothic</family><family>IPAexGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>

        <!-- 明朝系 MS フォント -->
        <alias>
          <family>Yu Mincho</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>
        <alias>
          <family>游明朝</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>
        <alias>
          <family>YuMincho</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>
        <alias>
          <family>MS PMincho</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>
        <alias>
          <family>ＭＳ Ｐ明朝</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>
        <alias>
          <family>MS Mincho</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>
        <alias>
          <family>ＭＳ 明朝</family>
          <prefer><family>IPAexMincho</family><family>Noto Serif CJK JP</family></prefer>
        </alias>

        <!-- PowerPoint 既定欧文フォント -->
        <alias>
          <family>Calibri</family>
          <prefer><family>Carlito</family><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>
        <alias>
          <family>Arial</family>
          <prefer><family>Liberation Sans</family><family>BIZ UDPGothic</family><family>Noto Sans CJK JP</family></prefer>
        </alias>
      </fontconfig>
    '';
  };

  # デスクトップシェル・テーマ・Polkit 連携が必要なパッケージ
  environment.systemPackages = with pkgs; [
    # Polkit ポリシー (com.bitwarden.Bitwarden.policy) を /run/current-system/sw/share/polkit-1/actions へ展開するためシステム側で導入
    bitwarden-desktop
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    bibata-cursors
    sddmTheme
  ];

  # Luciole のゴミ箱・USB 自動マウント・リモート FS (SFTP/SMB/WebDAV) サポート
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # 印刷 (CUPS) とネットワークプリンタ自動検出 (Avahi / mDNS)
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # KDE Connect (本体導入 + ファイアウォール TCP/UDP 1714-1764 自動開放)
  programs.kdeconnect.enable = true;

  # Polkit の有効化と、wheel グループによる指紋管理権限の許可
    security.polkit.enable = true;

    # Niri 起動時に Polkit 認証エージェント（パスワードダイアログ）を常駐させる
    systemd.user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };
}
