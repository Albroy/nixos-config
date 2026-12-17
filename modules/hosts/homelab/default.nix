{ inputs, config, ... }:

let
  aspects = config.modules.nixos;
in
{
  modules.nixos.homelab = {
    imports = [
      ./_hardware-configuration.nix
    ]
    ++ (with aspects; [
      base
      system
      shell
      alb
      sshd
    ]);

    networking.hostName = "homelab";

    my.sshd.authorizedKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINo5WLJRZrfuS9gwRJVUVCdb5U4B/PrpTwUoN9YI5acj"
    ];

    my.proxy.hosts = [
      "homelab.local"
      "192.168.1.61"
      "192.168.1.62"
    ];

    # homelab.local over mDNS
    services.resolved = {
      enable = true;
      settings.Resolve.MulticastDNS = "yes";
    };

    networking.networkmanager = {
      dns = "systemd-resolved";
      settings.connection."connection.mdns" = 2;
    };
    networking.firewall.allowedUDPPorts = [ 5353 ];

    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };
    systemd.sleep.settings.Sleep.AllowSuspend = "no";

    system.stateVersion = "26.11";
  };

  #   nix-build -A nixosConfigurations.homelab.config.system.build.toplevel
  nixosConfigurations.homelab = import (inputs.nixpkgs.outPath + "/nixos/lib/eval-config.nix") {
    system = null;
    modules = [ aspects.homelab ];
  };
}
