{
  modules.homeManager.desktop =
    { pkgs, ... }:
    let
      screenshot-menu = pkgs.writeShellApplication {
        name = "screenshot-menu";
        runtimeInputs = with pkgs; [
          rofi
          grimblast
          libnotify
          coreutils
          pinta
        ];
        text = builtins.readFile ./screenshot-menu.sh;
      };
    in
    {
      home.packages = with pkgs; [
        screenshot-menu
        grim
        grimblast
        slurp
        hyprpicker
        pinta
      ];
    };
}
