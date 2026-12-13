{ config, lib, ... }:

let
  theme = config.my.theme;
  c = theme.colors;
  rgb = color: "rgb(${lib.removePrefix "#" color})";
in
{
  modules.nixos.desktop = {
    # hyprlock handles the fingerprint itself (D-Bus); PAM would block on it first.
    security.pam.services.hyprlock.fprintAuth = false;
  };

  modules.homeManager.desktop =
    { config, osConfig, ... }:
    let
      hyprctl = "${config.wayland.windowManager.hyprland.package}/bin/hyprctl";
      dpms = action: "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"${action}\" })'";
    in
    {
      programs.hyprlock = {
        enable = true;
        settings = {
          general.hide_cursor = true;
          auth."fingerprint:enabled" = osConfig.services.fprintd.enable;

          background = [
            {
              path = "screenshot";
              blur_passes = 3;
              blur_size = 7;
              vibrancy = 0.0;
              color = rgb c.bg; # fallback if the screenshot fails
            }
          ];

          input-field = [
            {
              size = "300, 50";
              position = "0, -80";
              halign = "center";
              valign = "center";
              rounding = theme.radius;
              outline_thickness = 2;
              outer_color = rgb c.accent;
              inner_color = rgb c.bg-alt;
              font_color = rgb c.fg;
              check_color = rgb c.yellow;
              fail_color = rgb c.red;
              placeholder_text = "";
              fade_on_empty = false;
            }
          ];

          label = [
            {
              text = "$TIME";
              font_family = theme.font.family;
              font_size = 64;
              color = rgb c.fg;
              position = "0, 80";
              halign = "center";
              valign = "center";
            }
          ];
        };
      };

      services.hypridle = {
        enable = true;
        settings = {
          general = {
            lock_cmd = "pidof hyprlock || hyprlock";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = dpms "on";
          };

          listener = [
            {
              timeout = 300;
              on-timeout = "loginctl lock-session";
            }
            {
              timeout = 600;
              on-timeout = dpms "off";
              on-resume = dpms "on";
            }
            {
              timeout = 1200;
              on-timeout = "systemctl suspend";
            }
          ];
        };
      };
    };
}
