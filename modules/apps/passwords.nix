{
  modules.homeManager.apps =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        bitwarden-cli
        unstable.bitwarden-desktop
      ];
    };
}
