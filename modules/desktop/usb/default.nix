{
  modules.nixos.desktop = {
    services.udisks2.enable = true;
  };

  modules.homeManager.desktop =
    { pkgs, ... }:
    let
      mkUsbScript =
        name:
        pkgs.writeShellApplication {
          inherit name;
          runtimeInputs = with pkgs; [
            coreutils
            util-linux
            jq
            gawk
            gnugrep
            udisks
            rofi
            libnotify
            procps
          ];
          text = builtins.readFile ./${name}.sh;
        };
      usb-status = mkUsbScript "usb-status";
    in
    {
      home.packages = [
        (mkUsbScript "usb-mount")
        (mkUsbScript "usb-eject")
        usb-status
      ];

      # Mounted USB drives; usb-mount/usb-eject refresh it via SIGRTMIN+8.
      programs.waybar.settings.mainBar."custom/usb" = {
        exec = "${usb-status}/bin/usb-status";
        return-type = "json";
        interval = 30;
        signal = 8;
        on-click = "usb-eject";
        on-click-right = "usb-mount";
      };

      # .desktop entries so they show up in rofi drun
      xdg.desktopEntries = {
        usb-mount = {
          name = "Mount USB drive";
          exec = "usb-mount";
          icon = "media-eject";
          terminal = false;
        };
        usb-eject = {
          name = "Eject USB drive";
          exec = "usb-eject";
          icon = "media-eject";
          terminal = false;
        };
      };
    };
}
