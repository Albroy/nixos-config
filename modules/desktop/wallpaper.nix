{
  modules.homeManager.desktop =
    { config, pkgs, ... }:

    let
      wallpaper = "${config.home.homeDirectory}/Wallpaper2025/1.jpg";
    in
    {
      services.hyprpaper = {
        enable = true;
        package = pkgs.hyprpaper;
        settings = {
          splash = false;
          wallpaper = [
            {
              monitor = "";
              path = wallpaper;
              fit_mode = "cover";
            }
          ];
        };
      };
    };
}
