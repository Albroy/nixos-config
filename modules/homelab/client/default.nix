{ config, ... }:
let
  server = config.nixosConfigurations.homelab.config;
in
{
  modules.nixos.homelab-client =
    { config, lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.homelabClient;

      tool = pkgs.shellApp {
        name = "h-homelab-mdns";
        runtimeInputs = with pkgs; [
          iproute2
          iptables
          networkmanager
          systemd
          gnugrep
          gnused
          gawk
        ];
        runtimeEnv = {
          TAG = "homelab-mdns";
          HOST = cfg.host;
        };
        text = builtins.readFile ./homelab-mdns.sh;
      };
    in
    {
      options.my.homelabClient.host = mkOption {
        type = types.str;
        default = "${server.networking.hostName}.local";
        description = "Name queried by `h-homelab-mdns status`.";
      };

      config = {
        assertions = [
          {
            assertion = !config.networking.nftables.enable;
            message = "homelab-client only handles iptables.";
          }
        ];

        environment.systemPackages = [ tool ];

        networking.networkmanager.dispatcherScripts = [
          {
            type = "basic";
            source = pkgs.writeShellScript "homelab-mdns-down" ''
              [ "$2" = down ] && exec ${tool}/bin/h-homelab-mdns close-rules
              exit 0
            '';
          }
        ];
      };
    };
}
