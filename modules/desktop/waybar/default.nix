{ config, ... }:

let
  theme = config.my.theme;
in
{
  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      programs.waybar = {
        enable = true;
        package = pkgs.waybar;
        systemd.enable = true;

        settings = {
          mainBar = {
            layer = "top";
            position = "top";
            height = 36;
            spacing = 6;

            modules-left = [
              "hyprland/workspaces"
              "hyprland/submap"
            ];

            modules-center = [
              "hyprland/window"
            ];

            modules-right = [
              "privacy"
              "custom/usb"
              "backlight"
              "pulseaudio"
              "network"
              "cpu"
              "memory"
              "temperature"
              "battery"
              "clock"
              "tray"
            ];

            "hyprland/workspaces" = {
              format = "{id}{windows}";
              workspace-taskbar = {
                enable = true;
                icon-size = 14;
                max-icons = 2;
                orientation = "horizontal";
              };
              disable-scroll = true;
              all-outputs = false;
              persistent-workspaces = {
                "*" = 10;
              };
            };

            "hyprland/window" = {
              format = "{}";
              max-length = 50;
              separate-outputs = true;
            };

            "privacy" = {
              icon-size = 16;
              icon-spacing = 6;
            };

            "pulseaudio" = {
              format = "{icon} {volume}%";
              format-muted = "󰝟";
              format-icons = {
                default = [
                  "󰕿"
                  "󰖀"
                  "󰕾"
                ];
              };
              on-click = "pavucontrol";
              on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
              scroll-step = 5;
            };

            "backlight" = {
              format = "{icon} {percent}%";
              format-icons = [
                "󰃞"
                "󰃟"
                "󰃠"
              ];
              on-scroll-up = "brightnessctl set +5%";
              on-scroll-down = "brightnessctl set 5%-";
            };

            "network" = {
              format-wifi = "󰤨 {essid}";
              format-ethernet = "󰈀 {ipaddr}";
              format-disconnected = "󰤭";
              tooltip = true;
              on-click = "kitty -e nmtui";
            };

            "cpu".on-click = "kitty -e btop";
            "memory".on-click = "kitty -e btop";
            "temperature".on-click = "kitty -e btop";

            "battery" = {
              format = "{icon} {capacity}%";
              format-charging = "󰂄 {capacity}%";
              format-icons = [
                "󰂎"
                "󰁺"
                "󰁻"
                "󰁼"
                "󰁽"
                "󰁾"
                "󰁿"
                "󰂀"
                "󰂁"
                "󰂂"
                "󰁹"
              ];
            };

            "clock" = {
              format = "{:%H:%M}";
              tooltip-format = "{:%A %d %B %Y}";
            };

            "tray" = {
              icon-size = 16;
              spacing = 8;
            };
          };
        };
        style =
          theme.css
          + ''
            * {
                font-family: "${theme.font.family}";
                font-size: ${toString theme.font.size}px;
            }
          ''
          + builtins.readFile ./style.css;
      };
    };
}
