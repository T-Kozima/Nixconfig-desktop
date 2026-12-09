{ config, pkgs, ... }:
{
  imports = [
    ./common/neovim.nix
    ./common/packages.nix
    ./packages.nix
    ./programs.nix
    ./noctalia.nix
  ];

  # ユーザー基本設定
  home.username = "chronotokei";
  home.homeDirectory = "/home/chronotokei";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  home.sessionVariables = {
    FLAKE = "/home/chronotokei/dotfiles";
    EDITOR = "nvim";
    LANG = "ja_JP.UTF-8";
  };

  # GTK / Qt / dconf テーマ設定
  gtk = {
    enable = true;
    theme = {
      name = "TokyoNight-Dark";
      package = pkgs.tokyonight-gtk-theme;
    };
    iconTheme = {
      name = "WhiteSur-dark";
      package = pkgs.whitesur-icon-theme;
    };
    cursorTheme = {
      name = "WhiteSur-cursors";
      package = pkgs.whitesur-cursors;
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
    platformTheme.name = "gtk";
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
  };
}
