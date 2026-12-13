{
  modules.homeManager.desktop =
    { config, pkgs, ... }:
    {
      services.hyprsunset = {
        enable = true;
        settings.profile = [
          {
            time = "7:00";
            identity = true;
          }
          {
            time = "20:00";
            temperature = 4000;
          }
        ];
      };

      home.packages = [
        (pkgs.writeShellApplication {
          name = "night-light";
          runtimeInputs = with pkgs; [
            config.wayland.windowManager.hyprland.package
            rofi
            gawk
            systemd
            libnotify
          ];
          text = builtins.readFile ./night-light.sh;
        })
      ];

      xdg.desktopEntries.night-light = {
        name = "Night light";
        exec = "night-light";
        icon = "weather-clear-night";
        terminal = false;
      };
    };
}
