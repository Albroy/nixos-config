# Caddy on 443, one route per path, internal CA
#   my.proxy.routes.<name> = { path = "/<prefix>"; upstream = <port>; };  upstreamHost: VPN netns address for confined apps
{
  modules.nixos.proxy =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.proxy;

      route = r: ''
        redir ${r.path} ${r.path}/ 308
        handle ${r.path}/* {
          reverse_proxy ${r.upstreamHost}:${toString r.upstream}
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
                    description = "Port on upstreamHost";
                  };
                  upstreamHost = mkOption {
                    type = types.str;
                    default = "127.0.0.1";
                    description = "Host-local address only: loopback, or the VPN netns";
                  };
                };
              }
            )
          );
          default = { };
        };
        allowedSources = mkOption {
          type = types.listOf types.str;
          default = [ "192.168.1.0/24" ];
          description = "IPv4 subnets only";
        };
      };

      config = lib.mkIf (cfg.routes != { }) {
        assertions = [
          {
            assertion = lib.allUnique (lib.mapAttrsToList (_: r: r.path) cfg.routes);
            message = "duplicate paths : my.proxy.routes";
          }
          {
            assertion = cfg.allowedSources != [ ];
            message = "my.proxy.allowedSources is empty";
          }
        ];

        services.caddy = {
          enable = true;
          globalConfig = ''
            skip_install_trust # TODO
            # only TCP 443 open: h3 makes browsers hang, then fail
            servers {
              protocols h1 h2
            }
          '';
          virtualHosts.${lib.concatMapStringsSep ", " (h: "https://${h}") cfg.hosts}.extraConfig = ''
            tls internal
            ${lib.concatMapStrings route (lib.attrValues cfg.routes)}
          '';
        };

        networking.firewall =
          if config.networking.nftables.enable then
            {
              extraInputRules = "ip saddr { ${lib.concatStringsSep ", " cfg.allowedSources} } tcp dport 443 accept";
            }
          else
            {
              extraCommands = lib.concatMapStringsSep "\n" (
                s: "iptables -A nixos-fw -p tcp --dport 443 -s ${s} -j nixos-fw-accept"
              ) cfg.allowedSources;
            };
      };
    };
}
