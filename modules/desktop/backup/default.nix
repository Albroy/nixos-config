# TODO: let backup-home pick other restic target types
{
  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "backup-home";
          runtimeInputs = with pkgs; [
            restic
            util-linux
            jq
            coreutils
            rofi
            libnotify
          ];
          text = builtins.readFile ./backup-home.sh;
        })
      ];

      xdg.desktopEntries.backup-home = {
        name = "Back up home";
        exec = "backup-home";
        icon = "drive-harddisk";
        terminal = false;
      };
    };
}
