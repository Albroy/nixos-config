let
  layout = "fr";
in
{
  modules.nixos.system = {
    services.xserver.xkb = {
      inherit layout;
      variant = "";
    };
    console.keyMap = layout;
  };

  modules.homeManager.desktop = {
    wayland.windowManager.hyprland.settings.config.input.kb_layout = layout;
  };
}
