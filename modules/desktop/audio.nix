{
  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        pavucontrol
        pulseaudio
      ];
    };
}
