{ inputs, ... }:
let
  monochromePalette = ''
    primary = "#e2e6ee"
    on_primary = "#101114"
    primary_container = "#2c303a"
    on_primary_container = "#eceef2"

    secondary = "#a6adb9"
    on_secondary = "#101114"
    secondary_container = "#23262d"
    on_secondary_container = "#cfd4dc"

    tertiary = "#7f8794"
    on_tertiary = "#101114"
    tertiary_container = "#20232a"
    on_tertiary_container = "#b8c0ce"

    error = "#d9777f"
    on_error = "#101114"
    error_container = "#4a2328"
    on_error_container = "#f2c2c6"

    surface = "#101114"
    surface_container_low = "#14161a"
    surface_container = "#1a1c21"
    surface_container_high = "#22252c"
    surface_container_highest = "#2b2e36"
    on_surface = "#eceef2"
    on_surface_variant = "#8c929e"

    outline_variant = "#2b2e36"
    hover = "#252830"
    on_hover = "#f4f6f9"
    shadow = "#08090b"
    scrim = "#08090b"
  '';
in
{
  imports = [
    inputs.luciole.homeModules.default
  ];

  programs.luciole = {
    enable = true;
    settings = {
      schema_version = 1;
      browser = {
        color_scheme = "dark";
        density = "compact";
        background_opacity = 0.94;
        corner_radius_scale = 0.7;
        show_preview = true;
        terminal_command = "alacritty";
        date_format = "iso";
        time_format = "24h";
      };
    };
  };

  xdg.configFile."luciole/colors.toml".text = ''
    [colors]
    ${monochromePalette}
    [dark]
    ${monochromePalette}
  '';

  # デフォルトのファイルマネージャを Luciole に設定
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "dev.noctalia.luciole.desktop" ];
    };
  };
}
