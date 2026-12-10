{ inputs, lib, pkgs, ... }:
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
  # FileChooser は Nautilus 不要の gtk ポータルを明示指定してフリーズを防ぐ
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      niri = {
        default = lib.mkForce [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "gtk" ];
      };
      common = {
        default = [ "gtk" ];
      };
    };
  };

  # ディスプレイマネージャ (SDDM・モノクロ寄りのダークテーマ)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
    theme = "catppuccin-mocha-lavender";
    package = pkgs.kdePackages.sddm;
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
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "IBM Plex Sans" "BIZ UDPGothic" "BIZ UDGothic" "Noto Sans CJK JP" ];
    serif = [ "IBM Plex Serif" "Noto Serif CJK JP" ];
    monospace = [ "BlexMono Nerd Font" "IBM Plex Mono" "BIZ UDGothic" "Noto Sans Mono CJK JP" ];
  };

  # デスクトップシェル・テーマ・Polkit 連携が必要なパッケージ
  environment.systemPackages = with pkgs; [
    # Polkit ポリシー (com.bitwarden.Bitwarden.policy) を /run/current-system/sw/share/polkit-1/actions へ展開するためシステム側で導入
    bitwarden-desktop
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    awww
    bibata-cursors
    (catppuccin-sddm.override {
      flavor = "mocha";
      accent = "lavender";
      font = "IBM Plex Sans";
      fontSize = "9";
      background = "${../../wallpapers/walls-catppuccin-mocha/dark-waves.jpg}";
      loginBackground = true;
    })
  ];

  # Thunar の USB 自動マウント・ゴミ箱・リモート FS サポート
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # 印刷 (CUPS) とネットワークプリンタ自動検出 (Avahi / mDNS)
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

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
