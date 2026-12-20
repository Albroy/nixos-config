{
  modules.nixos.base =
    { lib, ... }:
    {
      options.my.monitoring = {
        listenAddress = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
          description = "Address exporter listens on";
        };
        probes = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "HTTPS URLs probed through the proxy";
        };
      };
    };
}
