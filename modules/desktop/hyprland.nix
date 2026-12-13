{ config, lib, ... }:

let
  theme = config.my.theme;
  c = theme.colors;
  # "#7aa2f7"
  rgba = hex: alpha: "rgba(${lib.removePrefix "#" hex}${alpha})";
in
{
  modules.nixos.desktop = {
    programs.hyprland.enable = true;
    hardware.graphics.enable = true;

    environment.pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];
  };

  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
      };

      home.packages = with pkgs; [
        libnotify
        wl-clipboard
        nautilus
      ];

      wayland.windowManager.hyprland.settings.config = {
        general = {
          gaps_in = 10;
          gaps_out = 20;
          border_size = 2;
          layout = "dwindle";
          resize_on_border = true;
          col = {
            active_border = {
              colors = [
                (rgba c.accent "ee")
                (rgba c.purple "ee")
              ];
              angle = 45;
            };
            inactive_border = rgba c.border "aa";
          };
        };

        input = {
          numlock_by_default = true;
          follow_mouse = 1;
          mouse_refocus = false;
          sensitivity = 0;

          touchpad = {
            natural_scroll = false;
            scroll_factor = 1.0;
            disable_while_typing = false;
          };
        };

        decoration = {
          rounding = theme.radius;
          active_opacity = 1.0;
          inactive_opacity = 0.9;
          fullscreen_opacity = 1.0;

          blur = {
            enabled = true;
            size = 4;
            passes = 4;
            ignore_opacity = true;
            xray = true;
          };

          shadow = {
            enabled = true;
            range = 16;
            render_power = 2;
          };
        };

        dwindle = {
          preserve_split = true;
        };

        binds = {
          workspace_back_and_forth = false;
          allow_workspace_cycles = true;
          pass_mouse_when_bound = false;
        };

        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          initial_workspace_tracking = 1;
          on_focus_under_fullscreen = 1;
          allow_session_lock_restore = true;
        };

        animations = {
          enabled = false;
        };
      };

      wayland.windowManager.hyprland.settings.env = [
        {
          _args = [
            "XMODIFIERS"
            "@im=fcitx"
          ];
        }
        {
          _args = [
            "SDL_IM_MODULE"
            "fcitx"
          ];
        }
        {
          _args = [
            "GLFW_IM_MODULE"
            "ibus"
          ];
        }
      ];
    };
}
