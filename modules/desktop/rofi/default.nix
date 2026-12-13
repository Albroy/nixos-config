{ config, ... }:

let
  theme = config.my.theme;
in
{
  modules.homeManager.desktop =
    { config, pkgs, ... }:
    let
      mkHyprScript =
        name:
        pkgs.writeShellApplication {
          inherit name;
          runtimeInputs = with pkgs; [
            config.wayland.windowManager.hyprland.package
            config.programs.rofi.finalPackage
            jq
            gawk
            coreutils
            libnotify
          ];
          text = builtins.readFile ./${name}.sh;
        };
    in
    {
      home.packages = map mkHyprScript [
        "hypr-focus"
        "hypr-window-join"
        "hypr-window-send"
      ];

      programs.rofi = {
        enable = true;
        package = pkgs.rofi;
        settings = {
          font = "${theme.font.family} ${toString theme.font.size}";
          modi = "drun,filebrowser,window,run";
          hover-select = false;
        };
        theme = "spotlight";
      };

      xdg.configFile."rofi/themes/spotlight.rasi".text = theme.rasi + builtins.readFile ./spotlight.rasi;
    };
}
