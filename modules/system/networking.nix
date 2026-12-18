{
  modules.nixos.system = {
    services.resolved = {
      enable = true;
      settings.Resolve.MulticastDNS = "resolve";
      settings.Resolve.LLMNR = "no";
    };

    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      # See homelab-client for on-demand opening
      settings.connection."connection.mdns" = 0;
    };
  };
}
