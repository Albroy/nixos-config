# Prometheus + Grafana ,Grafana at /grafana behind the proxy. Scrapes every enabled exporter; app aspects enable their own.
# Secrets (root, 0600): /var/lib/secrets/grafana-{admin-password,secret-key}
{ config, ... }:
let
  aspects = config.modules.nixos;
in
{
  modules.nixos.monitoring =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.monitoring;
      addr = cfg.listenAddress;
      host = lib.head config.my.proxy.hosts;
      exporters = config.services.prometheus.exporters;
      enabled = lib.filterAttrs (n: _: config.systemd.services ? "prometheus-${n}-exporter") exporters;
      scraped = removeAttrs enabled [ "blackbox" ];
      creds = "/run/credentials/grafana.service";
    in
    {
      imports = [ aspects.proxy ];

      options.my.monitoring = {
        grafana = {
          path = mkOption {
            type = types.str;
            default = "/grafana";
            description = "URL prefix";
          };
          adminPasswordFile = mkOption {
            type = types.str;
            default = "/var/lib/secrets/grafana-admin-password";
            description = "Read at runtime";
          };
          secretKeyFile = mkOption {
            type = types.str;
            default = "/var/lib/secrets/grafana-secret-key";
            description = "Read at runtime";
          };
        };
        retention = mkOption {
          type = types.str;
          default = "30d";
          description = "Prometheus retention";
        };
      };

      config = {
        assertions = lib.mapAttrsToList (name: e: {
          assertion = e.listenAddress == addr && !e.openFirewall;
          message = "exporter ${name}: must listen on my.monitoring.listenAddress (${addr}), no openFirewall";
        }) enabled;

        services.prometheus = {
          enable = true;
          listenAddress = "127.0.0.1";
          port = 9090;
          retentionTime = cfg.retention;
          globalConfig.scrape_interval = "30s";
          scrapeConfigs =
            lib.mapAttrsToList (name: e: {
              job_name = name;
              static_configs = [ { targets = [ "${e.listenAddress}:${toString e.port}" ]; } ];
            }) scraped
            ++ [
              {
                job_name = "caddy";
                static_configs = [ { targets = [ "127.0.0.1:2019" ]; } ];
              }
              {
                job_name = "probe";
                metrics_path = "/probe";
                params.module = [ "https_2xx" ];
                static_configs = [ { targets = cfg.probes; } ];
                relabel_configs = [
                  {
                    source_labels = [ "__address__" ];
                    target_label = "__param_target";
                  }
                  {
                    source_labels = [ "__param_target" ];
                    target_label = "instance";
                  }
                  {
                    target_label = "__address__";
                    replacement = "${addr}:${toString exporters.blackbox.port}";
                  }
                ];
              }
            ];

          exporters = {
            node = {
              enable = true;
              listenAddress = addr;
            };
            systemd = {
              enable = true;
              listenAddress = addr;
            };
            blackbox = {
              enable = true;
              listenAddress = addr;
              configFile = pkgs.writeText "blackbox.yml" (
                builtins.toJSON {
                  modules.https_2xx = {
                    prober = "http";
                    timeout = "5s";
                    http = {
                      valid_status_codes = [ 200 ];
                      preferred_ip_protocol = "ip4";
                      headers.Host = host;
                      tls_config = {
                        server_name = host;
                        insecure_skip_verify = true;
                      };
                    };
                  };
                }
              );
            };
          };
        };

        services.caddy.globalConfig = ''
          metrics {
            per_host
          }
        '';

        services.grafana = {
          enable = true;
          declarativePlugins = [ pkgs.grafanaPlugins.prometheus ];
          settings = {
            plugins.preinstall_disabled = true;
            server = {
              http_addr = "127.0.0.1";
              http_port = 3000;
              domain = host;
              root_url = "https://${host}${cfg.grafana.path}/";
              serve_from_sub_path = true;
            };
            security = {
              admin_password = "$__file{${creds}/admin-password}";
              secret_key = "$__file{${creds}/secret-key}";
              cookie_secure = true;
            };
            users.allow_sign_up = false;
            "auth.anonymous".enabled = false;
            analytics = {
              reporting_enabled = false;
              check_for_updates = false;
            };
          };
          provision = {
            enable = true;
            datasources.settings.datasources = [
              {
                name = "Prometheus";
                uid = "prometheus";
                type = "prometheus";
                url = "http://127.0.0.1:9090";
                isDefault = true;
              }
            ];
            # TODO: add dashboards
          };
        };
        systemd.services.grafana.serviceConfig.LoadCredential = [
          "admin-password:${cfg.grafana.adminPasswordFile}"
          "secret-key:${cfg.grafana.secretKeyFile}"
        ];

        my.proxy.routes.grafana = {
          inherit (cfg.grafana) path;
          upstream = config.services.grafana.settings.server.http_port;
        };
      };
    };
}
