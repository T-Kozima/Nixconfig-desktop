{ pkgs, ... }:
{
  # シェル・プロンプト
  programs.fish.enable = true;

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[❯](bold #e2e6ee)";
        error_symbol = "[❯](bold #d9777f)";
      };
    };
  };

  # Alacritty (Monochrome Slate)
  programs.alacritty = {
    enable = true;
    settings = {
      window = {
        padding = {
          x = 14;
          y = 14;
        };
        opacity = 0.92;
        decorations = "None";
        dimensions = {
          columns = 96;
          lines = 26;
        };
      };

      font = {
        normal = {
          family = "BlexMono Nerd Font";
          style = "Regular";
        };
        bold = {
          family = "BlexMono Nerd Font";
          style = "Bold";
        };
        italic = {
          family = "BlexMono Nerd Font";
          style = "Italic";
        };
        size = 11.0;
      };

      colors = {
        primary = {
          background = "0x101114";
          foreground = "0xeceef2";
          dim_foreground = "0x8c929e";
        };
        cursor = {
          text = "0x101114";
          cursor = "0xe2e6ee";
        };
        vi_mode_cursor = {
          text = "0x101114";
          cursor = "0xa6adb9";
        };
        search = {
          matches = {
            foreground = "0x101114";
            background = "0x4b505c";
          };
          focused_match = {
            foreground = "0x101114";
            background = "0xe2e6ee";
          };
        };
        hints = {
          start = {
            foreground = "0x101114";
            background = "0xd8c38a";
          };
          end = {
            foreground = "0x101114";
            background = "0x4b505c";
          };
        };
        normal = {
          black = "0x1a1c21";
          red = "0xd9777f";
          green = "0x8db89d";
          yellow = "0xd8c38a";
          blue = "0x8ea8cc";
          magenta = "0xb39bc8";
          cyan = "0x82b4bc";
          white = "0xcfd4dc";
        };
        bright = {
          black = "0x4b505c";
          red = "0xe39198";
          green = "0xa4cab2";
          yellow = "0xe4d3a4";
          blue = "0xa8bedd";
          magenta = "0xc6b2d8";
          cyan = "0x9cc6cd";
          white = "0xeceef2";
        };
      };
    };
  };

  # Foot (Monochrome Slate)
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "BlexMono Nerd Font:size=11";
        pad = "14x14 center";
      };

      "colors-dark" = {
        alpha = "0.92";
        background = "101114";
        foreground = "eceef2";

        regular0 = "1a1c21";
        regular1 = "d9777f";
        regular2 = "8db89d";
        regular3 = "d8c38a";
        regular4 = "8ea8cc";
        regular5 = "b39bc8";
        regular6 = "82b4bc";
        regular7 = "cfd4dc";

        bright0 = "4b505c";
        bright1 = "e39198";
        bright2 = "a4cab2";
        bright3 = "e4d3a4";
        bright4 = "a8bedd";
        bright5 = "c6b2d8";
        bright6 = "9cc6cd";
        bright7 = "eceef2";
      };
    };
  };

  # Fuzzel (Monochrome Slate)
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "IBM Plex Sans:size=13";
        terminal = "${pkgs.foot}/bin/foot";
        prompt = "❯ ";
        lines = 10;
        width = 45;
        horizontal-pad = 20;
        vertical-pad = 16;
        inner-pad = 8;
      };

      colors = {
        background = "101114eb";
        text = "eceef2ff";
        match = "ffffffff";
        selection = "252830ff";
        selection-text = "ffffffff";
        border = "2b2e36ff";
      };

      border = {
        width = 1;
        radius = 8;
      };
    };
  };

  # KDE Connect (Niri セッションでの自動常駐とトレイ表示)
  services.kdeconnect = {
    enable = true;
    indicator = true;
  };
}
