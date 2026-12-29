# Nix Black custom palette for Noctalia (warm neutral/grayscale, no blue).
{
  version = 2;
  base = "Nix Black";
  dark = {
    primary = "#e8e6e3";
    on_primary = "#1a1918";
    secondary = "#b8b4ad";
    on_secondary = "#171615";
    tertiary = "#d9a373";
    on_tertiary = "#1b1714";
    error = "#ff7a70";
    on_error = "#2a0f0d";
    surface = "#0a0a0a";
    on_surface = "#ecebe8";
    surface_container = "#171716";
    on_surface_variant = "#b5b2ac";
    outline_variant = "#3a3937";
    hover = "#262523";
    on_hover = "#faf9f7";
    terminal = {
      background = "#0b0b0b";
      foreground = "#e9e7e2";
      cursor = "#f5f3ee";
      cursor_text = "#111111";
      selection_bg = "#3a3835";
      selection_fg = "#faf9f5";
      normal = {
        black = "#171716";
        red = "#e06c62";
        green = "#a7b88a";
        yellow = "#d9b56f";
        blue = "#8e8a84";
        magenta = "#c39a9a";
        cyan = "#b3b0a6";
        white = "#dedcd7";
      };
      bright = {
        black = "#3a3937";
        red = "#ff8b80";
        green = "#c2d3a3";
        yellow = "#f0cc85";
        blue = "#aaa59e";
        magenta = "#dcb5b3";
        cyan = "#cbc7bc";
        white = "#faf9f6";
      };
    };
  };
}
