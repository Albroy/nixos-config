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
      '';

      # too late for a udev rule on BAT0, so wait for it here.
      systemd.services.battery-charge-mode = {
        description = "Set battery charge mode to Long_Life, writable by users";
        wantedBy = [ "multi-user.target" ];
        unitConfig.ConditionPathExists = "/sys/class/power_supply/BAT0";
        serviceConfig.Type = "oneshot";
        path = [ pkgs.coreutils ];
        script = ''
          f=/sys/class/power_supply/BAT0/charge_types
          for _ in $(seq 30); do [ -e "$f" ] && break; sleep 1; done
          [ -e "$f" ] || exit 0
          echo Long_Life > "$f"
          chgrp users "$f"
          chmod g+w "$f"
        '';
      };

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
