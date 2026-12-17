{
  modules.homeManager.apps =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        unstable.discord
        whatsapp-electron
        unstable.signal-desktop
      ];
    };
}
