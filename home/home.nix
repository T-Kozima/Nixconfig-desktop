{ config, pkgs, ... }:
{
  imports = [
    ./common/neovim.nix
    ./common/packages.nix
    ./packages.nix
    ./programs.nix
    ./noctalia.nix
    ./luciole.nix
  ];

  # ユーザー基本設定
  home.username = "chronotokei";
  home.homeDirectory = "/home/chronotokei";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  systemd.user.startServices = "sd-switch";

  home.sessionVariables = {
    FLAKE = "/home/chronotokei/dotfiles";
    EDITOR = "nvim";
    BROWSER = "zen";
    LANG = "ja_JP.UTF-8";
  };

  # GTK / Qt / dconf テーマ設定 (Monochrome Slate)
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    cursorTheme = {
      name = "Bibata-Modern-Classic";
      package = pkgs.bibata-cursors;
      size = 24;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
    gtk4 = {
      theme = config.gtk.theme;
      extraConfig = {
        gtk-application-prefer-dark-theme = true;
      };
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "adwaita-dark";
  };

  # XDG 設定ファイル・デスクトップエントリ
  xdg.configFile."niri/config.kdl".source = ./niri.kdl;
  xdg.configFile."quickshell".source = ./quickshell;

  xdg.desktopEntries.zen = {
    name = "Zen Browser";
    genericName = "Web Browser";
    exec = "zen %U";
    icon = "zen-browser";
    terminal = false;
    categories = [ "Network" "WebBrowser" ];
    mimeType = [
      "text/html"
      "text/xml"
      "application/xhtml+xml"
      "application/vnd.mozilla.xul+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ];
    settings = {
      StartupWMClass = "zen";
    };
  };

  # デフォルトブラウザを Zen Browser に固定（home/luciole.nix の設定とマージされる）
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "zen.desktop" ];
      "x-scheme-handler/http" = [ "zen.desktop" ];
      "x-scheme-handler/https" = [ "zen.desktop" ];
      "x-scheme-handler/about" = [ "zen.desktop" ];
      "x-scheme-handler/unknown" = [ "zen.desktop" ];
    };
  };
}
