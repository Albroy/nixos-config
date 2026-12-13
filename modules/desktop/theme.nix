{ config, lib, ... }:

let
  inherit (lib) mkOption types;
  cfg = config.my.theme;

  alphaHex =
    opacity:
    let
      h = lib.toLower (lib.toHexString (builtins.floor (opacity * 255 + 0.5)));
    in
    if builtins.stringLength h == 1 then "0${h}" else h;
in
{
  options.my.theme = {
    colors = mkOption {
      type = types.attrsOf types.str;
      default = {
        bg = "#0c0c0e";
        bg-dark = "#08080a";
        bg-alt = "#17171b";
        bg-highlight = "#232329";
        border = "#36373f";
        fg = "#cdd0dc";
        fg-dim = "#a7abb9";
        muted = "#5d6173";
        accent = "#7aa2f7";
        cyan = "#7dcfff";
        green = "#9ece6a";
        yellow = "#e0af68";
        orange = "#ff9e64";
        red = "#f7768e";
        purple = "#bb9af7";
      };
    };

    font = {
      family = mkOption {
        type = types.str;
        default = "JetBrainsMono Nerd Font";
      };
      size = mkOption {
        type = types.int;
        default = 12;
      };
    };

    radius = mkOption {
      type = types.int;
      default = 10;
      description = "Shared corner radius (px): Hyprland windows, rofi";
    };

    barOpacity = mkOption {
      type = types.float;
      default = 0.92;
      description = "Waybar background opacity (more opaque than kitty/rofi)";
    };

    opacity = mkOption {
      type = types.float;
      default = 0.7;
      description = "Translucent background opacity (kitty, rofi)";
    };

    # --- derived, read-only ---
    alpha = mkOption {
      type = types.str;
      readOnly = true;
      default = alphaHex cfg.opacity;
    };

    css = mkOption {
      type = types.lines;
      readOnly = true;
      description = "GTK CSS header: @define-color <name> <color>;";
      default = lib.concatStrings (
        lib.mapAttrsToList (n: v: "@define-color ${n} ${v};\n") cfg.colors
        ++ [
          "@define-color bg-translucent alpha(@bg, ${toString cfg.opacity});\n"
          "@define-color bg-bar alpha(@bg-dark, ${toString cfg.barOpacity});\n"
        ]
      );
    };

    rasi = mkOption {
      type = types.lines;
      readOnly = true;
      description = "rasi header: color variables (+ bg-translucent)";
      default = ''
        * {
        ${
          lib.concatStrings (lib.mapAttrsToList (n: v: "    ${n}: ${v};\n") cfg.colors)
        }    bg-translucent: ${cfg.colors.bg}${cfg.alpha};
            radius: ${toString cfg.radius}px;
        }
      '';
    };
  };
}
