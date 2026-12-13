{
  modules.homeManager.apps =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        discord
        whatsapp-electron
        unstable.signal-desktop
      ];
    };
}
