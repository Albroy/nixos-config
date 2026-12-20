{ inputs, config, ... }:

let
  aspects = config.modules.nixos;
in
{
  modules.nixos.homelab =
    { lib, ... }:
    {
      imports = with aspects; [
        base
        system
        shell
        alb
        sshd
        paperless
        monitoring
      ];

      networking.hostName = "homelab";

      my.sshd.authorizedKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINo5WLJRZrfuS9gwRJVUVCdb5U4B/PrpTwUoN9YI5acj"
      ];

      services.resolved.settings.Resolve.MulticastDNS = lib.mkForce "yes";
      networking.networkmanager.settings.connection."connection.mdns" = lib.mkForce 2;
      networking.firewall.allowedUDPPorts = [ 5353 ];

      services.logind.settings.Login = {
        HandleLidSwitch = "ignore";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked = "ignore";
      };
      systemd.sleep.settings.Sleep.AllowSuspend = "no";

      system.stateVersion = "26.11";
    };

  nixosConfigurations.homelab = import (inputs.nixpkgs.outPath + "/nixos/lib/eval-config.nix") {
    system = null;
    modules = [
      aspects.homelab
      ../../../hardware-configuration.nix
    ];
  };
}
