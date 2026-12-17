# Key-only SSH
{ config, ... }:
let
  defaultUser = config.my.user.name;
in
{
  modules.nixos.sshd =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.sshd;
      port = toString (lib.head config.services.openssh.ports);
    in
    {
      options.my.sshd = {
        user = mkOption {
          type = types.str;
          default = defaultUser;
          description = "Only login allowed over SSH";
        };
        authorizedKeys = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Public keys allowed for my.sshd.user";
        };
        allowedSources = mkOption {
          type = types.listOf types.str;
          default = [ "192.168.1.0/24" ];
          description = "IPv4 subnets only";
        };
      };

      config = {
        assertions = [
          {
            assertion = cfg.authorizedKeys != [ ];
            message = "my.sshd.authorizedKeys is empty";
          }
          {
            assertion = cfg.allowedSources != [ ];
            message = "my.sshd.allowedSources is empty";
          }
        ];

        services.openssh = {
          enable = true;
          openFirewall = false;
          authorizedKeysInHomedir = false;
          hostKeys = [
            {
              type = "ed25519";
              path = "/etc/ssh/ssh_host_ed25519_key";
            }
            {
              type = "mldsa44-ed25519"; # lol https://en.wikipedia.org/wiki/ML-DSA
              path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
            }
          ];
          settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PermitRootLogin = "no";
            AllowUsers = [ cfg.user ];
            AllowAgentForwarding = false;
            AddressFamily = "inet";
          };
        };

        users.users.${cfg.user}.openssh.authorizedKeys.keys = cfg.authorizedKeys;

        networking.firewall =
          if config.networking.nftables.enable then
            {
              extraInputRules = "ip saddr { ${lib.concatStringsSep ", " cfg.allowedSources} } tcp dport ${port} accept";
            }
          else
            {
              extraCommands = lib.concatMapStringsSep "\n" (
                s: "iptables -A nixos-fw -p tcp --dport ${port} -s ${s} -j nixos-fw-accept"
              ) cfg.allowedSources;
            };
      };
    };
}
