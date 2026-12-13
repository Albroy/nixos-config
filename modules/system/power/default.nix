{
  modules.nixos.system =
    { pkgs, ... }:
    let
      power-on-battery = pkgs.writeShellApplication {
        name = "power-on-battery";
        runtimeInputs = [ pkgs.power-profiles-daemon ];
        text = builtins.readFile ./power-on-battery.sh;
      };
    in
    {
      services.power-profiles-daemon.enable = true;

      services.udev.extraRules = ''
        SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="0", TAG+="systemd", ENV{SYSTEMD_WANTS}+="power-on-battery.service"

        # Battery charge mode: Long_Life at boot, writable by `users` for battery-mode.
        ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT0", TEST=="charge_types", ATTR{charge_types}="Long_Life", RUN+="${pkgs.coreutils}/bin/chgrp users /sys%p/charge_types", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys%p/charge_types"
      '';

      systemd.services.power-on-battery = {
        description = "Set power profile from battery level on AC unplug";
        after = [ "power-profiles-daemon.service" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${power-on-battery}/bin/power-on-battery";
        };
      };
    };

  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages =
        map
          (
            name:
            pkgs.writeShellApplication {
              inherit name;
              runtimeInputs = with pkgs; [
                power-profiles-daemon
                rofi
                gawk
                gnused
                gnugrep
                coreutils
                libnotify
              ];
              text = builtins.readFile ./${name}.sh;
            }
          )
          [
            "power-menu"
            "battery-mode"
          ];

      xdg.desktopEntries = {
        power-menu = {
          name = "Power profile";
          exec = "power-menu";
          icon = "battery";
          terminal = false;
        };
        battery-mode = {
          name = "Battery charge mode";
          exec = "battery-mode";
          icon = "battery";
          terminal = false;
        };
      };
    };
}
