{ inputs, ... }:
{
  flake-file.inputs.vpn-confinement = {
    url = "git+https://github.com/Maroka-chan/VPN-Confinement?shallow=1";
    flake = false;
  };

  modules.nixos.vpn =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption mkEnableOption types;
      cfg = config.my.vpn;
      ns = "wg";
      confinedAttrs = lib.filterAttrs (_: s: s.my.vpn.enable) config.systemd.services;
      confined = lib.attrValues confinedAttrs;
    in
    {
      key = "aspect-vpn";

      imports = [ "${inputs.vpn-confinement}/modules/vpn-netns.nix" ];

      options.my.vpn = {
        enable = mkEnableOption "the WireGuard namespace";
        configFile = mkOption {
          type = types.str;
          default = "/var/lib/secrets/wg.conf";
          description = "wg-quick config, read at runtime on the target host.";
        };
        allowedIngress = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [ "192.168.1.0/24" ];
          description = "Extra sources allowed to reach mapped ports. The host itself always can.";
        };
        checkUrl = mkOption {
          type = types.str;
          default = "https://ipinfo.io/ip";
          description = "Returns the caller's public IP as plain text. Used by vpn-check.";
        };
      };

      options.systemd.services = mkOption {
        type = types.attrsOf (
          types.submodule (
            { config, ... }:
            {
              options.my.vpn = {
                enable = mkEnableOption "routing this service through the WireGuard namespace only";
                ports = mkOption {
                  type = types.listOf types.port;
                  default = [ ];
                  description = "Ports forwarded from the host into the namespace.";
                };
              };
              config = lib.mkIf config.my.vpn.enable {
                vpnConfinement = {
                  enable = true;
                  vpnNamespace = ns;
                };
                # blocks setns: else a root service can rejoin the host netns (nsenter -t 1 -n)
                serviceConfig.RestrictNamespaces = lib.mkDefault true;
                # no .conf yet: skipped instead of failed, like wg.service it is bound to
                unitConfig.ConditionPathExists = cfg.configFile;
              };
            }
          )
        );
      };

      config = {
        # Fail closed: no silent fallback to the host network.
        assertions = [
          {
            assertion = confined == [ ] || cfg.enable;
            message = "A service sets my.vpn.enable but my.vpn.enable (the namespace) is off.";
          }
          {
            assertion = lib.allUnique (lib.concatMap (s: s.my.vpn.ports) confined);
            message = "duplicate ports : my.vpn.ports";
          }
        ]
        # fail loud instead of letting a service module lower it silently
        ++ lib.concatLists (
          lib.mapAttrsToList (
            name: s:
            let
              sc = s.serviceConfig;
              user = sc.User or null;
              ambient = lib.toList (sc.AmbientCapabilities or [ ]);
            in
            [
              {
                assertion = (sc.RestrictNamespaces or false) == true;
                message = "${name}: RestrictNamespaces must stay true in the VPN netns (nsenter escape)";
              }
              {
                # root in the netns can flush its firewall or start host units over D-Bus
                assertion = (sc.DynamicUser or false) == true || (user != null && user != "root");
                message = "${name}: confined services must not run as root";
              }
              {
                assertion = lib.all (c: !lib.hasInfix "CAP_NET_ADMIN" c && !lib.hasInfix "CAP_SYS_ADMIN" c) ambient;
                message = "${name}: no CAP_NET_ADMIN / CAP_SYS_ADMIN in the VPN netns";
              }
            ]
          ) confinedAttrs
        );

        vpnNamespaces = lib.mkIf cfg.enable {
          ${ns} = {
            enable = true;
            wireguardConfigFile = cfg.configFile;
            inherit (cfg) allowedIngress;
            portMappings = lib.concatMap (s: s.my.vpn.ports) confined;
          };
        };

        # Read at runtime, absent until provisioned: the switch stays clean, nothing runs outside the tunnel,
        # `systemctl start wg` once the file is there.
        systemd.services = lib.mkIf cfg.enable {
          ${ns}.unitConfig.ConditionPathExists = cfg.configFile;
          "${ns}-tunnel".unitConfig.ConditionPathExists = cfg.configFile;
        };

        # vpntunnel gives curl the same DNS isolation as confined services.
        programs.vpntunnel.enable = cfg.enable;

        environment.systemPackages = lib.mkIf cfg.enable [
          (pkgs.shellApp {
            name = "vpn-check";
            runtimeInputs = with pkgs; [
              curl
              iproute2
              iptables
              gawk
              getent
              coreutils
              diffutils
              gnugrep
              systemd
              util-linux
              wireguard-tools
            ];
            runtimeEnv = {
              NS = ns;
              URL = cfg.checkUrl;
              BRIDGE = config.vpnNamespaces.${ns}.bridgeAddress;
              SERVICES = lib.concatStringsSep " " (lib.attrNames confinedAttrs);
            };
            text = builtins.readFile ./vpn-check.sh;
          })
        ];
      };
    };
}
