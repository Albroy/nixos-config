{ config, lib, ... }:

let
  user = config.my.user;
  gpuFilter = config.my.gaming.gpuFilter;
in
{
  # (hosts/<host>/default.nix).
  options.my.gaming.gpuFilter = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "Intel";
    description = "GPU name substring DXVK/VKD3D must pick in Steam (avoids llvmpipe). null = no filter.";
  };

  config.modules.nixos.apps =
    { pkgs, ... }:
    {
      programs.steam = {
        enable = true;
        extraCompatPackages = [ pkgs.proton-ge-bin ];

        package = lib.mkIf (gpuFilter != null) (
          pkgs.steam.override {
            extraEnv = {
              DXVK_FILTER_DEVICE_NAME = gpuFilter;
              VKD3D_FILTER_DEVICE_NAME = gpuFilter;
            };
          }
        );
      };

      programs.gamemode = {
        enable = true;
        settings.general.renice = 10;
      };
      users.users.${user.name}.extraGroups = [ "gamemode" ];

      programs.gamescope.enable = true;

      services.power-profiles-daemon.enable = true;
    };

  config.modules.homeManager.apps = {
    wayland.windowManager.hyprland.settings.window_rule = [
      {
        name = "steam-games-fullscreen";
        match.class = "^steam_app_.*$";
        fullscreen = true;
      }
      {
        name = "steam-client-aside";
        match.class = "^steam$";
        workspace = "10 silent";
        no_initial_focus = true;
      }
    ];
  };
}
