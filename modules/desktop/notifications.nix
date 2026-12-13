{ config, ... }:

let
  theme = config.my.theme;
  c = theme.colors;
in
{
  modules.homeManager.desktop = {
    services.mako = {
      enable = true;
      settings = {
        font = "${theme.font.family} ${toString theme.font.size}";
        background-color = "${c.bg}${theme.alpha}";
        text-color = c.fg;
        border-color = c.accent;
        border-size = 2;
        border-radius = theme.radius;
        padding = "10";
        margin = "10";
        width = 350;
        default-timeout = 5000;
        anchor = "top-right";

        "urgency=critical" = {
          border-color = c.red;
          default-timeout = 0;
        };
      };
    };
  };
}
