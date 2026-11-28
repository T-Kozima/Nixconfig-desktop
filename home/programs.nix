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
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
    };
  };

  # Alacritty (Tokyo Night Storm)
  programs.alacritty = {
    enable = true;
    settings = {
      window = {
        padding = {
          x = 12;
          y = 12;
        };
        opacity = 0.90;
        decorations = "None";
        dimensions = {
          columns = 90;
          lines = 24;
        };
      };

      font = {
        normal = {
          family = "Noto Sans Mono";
          style = "Regular";
        };
        bold = {
          family = "Noto Sans Mono";
          style = "Bold";
        };
        italic = {
          family = "Noto Sans Mono";
          style = "Italic";
        };
        size = 11.0;
      };

      colors = {
        primary = {
          background = "0x1a1b26";
          foreground = "0xc0caf5";
          dim_foreground = "0xa9b1d6";
        };
        cursor = {
          text = "0x1a1b26";
          cursor = "0xc0caf5";
        };
        vi_mode_cursor = {
          text = "0x1a1b26";
          cursor = "0x7aa2f7";
        };
        search = {
          matches = {
            foreground = "0x1a1b26";
            background = "0x3b4261";
          };
          focused_match = {
            foreground = "0x1a1b26";
            background = "0x9ece6a";
          };
        };
        hints = {
          start = {
            foreground = "0x1a1b26";
            background = "0xe0af68";
          };
          end = {
            foreground = "0x1a1b26";
            background = "0x3b4261";
          };
        };
        normal = {
          black = "0x15161e";
          red = "0xf7768e";
          green = "0x9ece6a";
          yellow = "0xe0af68";
          blue = "0x7aa2f7";
          magenta = "0xbb9af7";
          cyan = "0x7dcfff";
          white = "0xa9b1d6";
        };
        bright = {
          black = "0x414868";
          red = "0xf7768e";
          green = "0x9ece6a";
          yellow = "0xe0af68";
          blue = "0x7aa2f7";
          magenta = "0xbb9af7";
          cyan = "0x7dcfff";
          white = "0xc0caf5";
        };
      };
    };
  };

  # Foot (Tokyo Night Storm)
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "monospace:size=12";
        pad = "12x12 center";
      };

      "colors-dark" = {
        alpha = "0.90";
        background = "1a1b26";
        foreground = "c0caf5";

        regular0 = "15161e";
        regular1 = "f7768e";
        regular2 = "9ece6a";
        regular3 = "e0af68";
        regular4 = "7aa2f7";
        regular5 = "bb9af7";
        regular6 = "7dcfff";
        regular7 = "a9b1d6";

        bright0 = "414868";
        bright1 = "f7768e";
        bright2 = "9ece6a";
        bright3 = "e0af68";
        bright4 = "7aa2f7";
        bright5 = "bb9af7";
        bright6 = "7dcfff";
        bright7 = "c0caf5";
      };
    };
  };

  # Fuzzel (Tokyo Night Storm)
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "monospace:size=14";
        terminal = "${pkgs.foot}/bin/foot";
        prompt = "❯ ";
        lines = 10;
        width = 45;
        horizontal-pad = 20;
        vertical-pad = 20;
        inner-pad = 10;
      };

      colors = {
        background = "1a1b26e6";
        text = "c0caf5ff";
        match = "ff9e64ff";
        selection = "3b4261ff";
        selection-text = "c0caf5ff";
        border = "7aa2f7ff";
      };

      border = {
        width = 2;
        radius = 16;
      };
    };
  };
}
