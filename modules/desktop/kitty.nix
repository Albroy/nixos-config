{ config, ... }:

let
  theme = config.my.theme;
  c = theme.colors;
in
{
  modules.homeManager.desktop = {
    programs.kitty = {
      enable = true;

      settings = {
        background_opacity = toString theme.opacity;
        dynamic_background_opacity = true;

        background = c.bg;
        foreground = c.fg;
        selection_background = c.bg-highlight;
        selection_foreground = c.fg;
        url_color = c.cyan;

        cursor = c.fg;
        cursor_text_color = c.bg;
        cursor_shape = "beam";

        # normal / bright
        color0 = c.bg-dark;
        color8 = c.border;
        color1 = c.red;
        color9 = c.red;
        color2 = c.green;
        color10 = c.green;
        color3 = c.yellow;
        color11 = c.yellow;
        color4 = c.accent;
        color12 = c.accent;
        color5 = c.purple;
        color13 = c.purple;
        color6 = c.cyan;
        color14 = c.cyan;
        color7 = c.fg-dim;
        color15 = c.fg;

        active_border_color = c.accent;
        inactive_border_color = c.border;

        font_family = theme.font.family;
        font_size = theme.font.size;

        window_padding_width = 12;
      };
    };
  };
}
