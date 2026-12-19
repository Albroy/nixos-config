# Caddy on 443, one route per path, internal CA
#   my.proxy.routes.<name> = { path = "/<prefix>"; upstream = <port>; };
{
  modules.nixos.proxy =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.proxy;

      route = r: ''
        redir ${r.path} ${r.path}/ 308
        handle ${r.path}/* {
          reverse_proxy 127.0.0.1:${toString r.upstream}
        }
      '';
    in
    {
      key = "aspect-proxy";

      options.my.proxy = {
        hosts = mkOption {
          type = types.listOf types.str;
          default = [ "${config.networking.hostName}.local" ];
          description = "Names in the certificate";
        };
        routes = mkOption {
          type = types.attrsOf (
            types.submodule (
              { name, ... }:
              {
                options = {
                  path = mkOption {
                    type = types.strMatching "(/[A-Za-z0-9._-]+)+";
                    default = "/${name}";
                    description = "Prefix, kept upstream";
                  };
                  upstream = mkOption {
                    type = types.port;
                    description = "Port on 127.0.0.1";
                  };
                };
              }
            )
          );
          default = { };
        };
      };

      config = lib.mkIf (cfg.routes != { }) {
        assertions = [
          {
            assertion = lib.allUnique (lib.mapAttrsToList (_: r: r.path) cfg.routes);
            message = "duplicate paths : my.proxy.routes";
          }
        ];

        services.caddy = {
          enable = true;
          globalConfig = "skip_install_trust"; # TODO
          virtualHosts.${lib.concatMapStringsSep ", " (h: "https://${h}") cfg.hosts}.extraConfig = ''
            tls internal
            ${lib.concatMapStrings route (lib.attrValues cfg.routes)}
          '';
        };

        networking.firewall.allowedTCPPorts = [ 443 ];
      };
    };
}
