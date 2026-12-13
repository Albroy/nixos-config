{ config, lib, ... }:

let
  c = config.my.theme.colors;
  hex = lib.removePrefix "#";
in
{
  modules.nixos.desktop = {
    security.pam.services.swaylock = { };
  };

  modules.homeManager.desktop =
    { config, pkgs, ... }:
    let
      hyprctl = "${config.wayland.windowManager.hyprland.package}/bin/hyprctl";
    in
    {
      programs.swaylock = {
        enable = true;
        package = pkgs.swaylock-effects;

        settings = {
          screenshots = true;
          effect-blur = "7x5";
          effect-greyscale = true;
          clock = true;
          indicator = true;

          ring-color = hex c.accent;
          key-hl-color = hex c.green;
          bs-hl-color = hex c.red;
          inside-color = "${hex c.bg}cc";
          ring-ver-color = hex c.cyan;
          inside-ver-color = "${hex c.bg}cc";
          ring-wrong-color = hex c.red;
          inside-wrong-color = "${hex c.bg}cc";
          ring-clear-color = hex c.yellow;
          inside-clear-color = "${hex c.bg}cc";
          text-color = hex c.fg;
          text-ver-color = hex c.fg;
          text-wrong-color = hex c.red;
          text-clear-color = hex c.fg;
          line-color = "00000000";
          line-ver-color = "00000000";
          line-wrong-color = "00000000";
          line-clear-color = "00000000";
          separator-color = "00000000";
        };
      };

      services.swayidle = {
        enable = true;

        timeouts = [
          {
            timeout = 300;
            command = "${pkgs.swaylock-effects}/bin/swaylock -f";
          }
          {
            timeout = 600;
            command = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"off\" })'";
            resumeCommand = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"on\" })'";
          }
          {
            timeout = 1200;
            command = "${pkgs.systemd}/bin/systemctl suspend";
          }
        ];

        events = {
          "before-sleep" = "${pkgs.swaylock-effects}/bin/swaylock -f";
          "after-resume" = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
        };
      };

    };
}
