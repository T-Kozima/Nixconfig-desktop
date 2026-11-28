{ inputs, lib, pkgs, ... }:
{
  # Wayland / Niri セッション基盤
  programs.dconf.enable = true;
  programs.xwayland.enable = true;
  programs.niri.enable = true;

  # swaylock でロック解除できるように PAM を設定
  security.pam.services.swaylock = { };

  environment.sessionVariables = {
    XDG_CURRENT_DESKTOP = "niri";
    NIXOS_OZONE_WL = "1";
  };

  # XDG Desktop Portal
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      niri = {
        default = lib.mkForce [ "hyprland" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "hyprland" ];
      };
      common = {
        default = [ "hyprland" "gtk" ];
      };
    };
  };

  # ディスプレイマネージャ (SDDM + Catppuccin Mocha)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
    theme = "catppuccin-mocha-mauve";
    package = pkgs.kdePackages.sddm;
    settings = {
      Theme = {
        CursorTheme = "Vanilla-DMZ";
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
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  # デスクトップシェル・テーマ関連パッケージ
  environment.systemPackages = with pkgs; [
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    awww
    vanilla-dmz
    (catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
      font = "Noto Sans";
      fontSize = "9";
      background = "${../../wallpapers/walls-catppuccin-mocha/3d-model.jpg}";
      loginBackground = true;
    })
  ];
}
