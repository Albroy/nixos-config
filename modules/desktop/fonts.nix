{
  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        font-awesome
        noto-fonts
        noto-fonts-color-emoji
      ];
    };
}
