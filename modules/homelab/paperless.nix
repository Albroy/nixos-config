# Paperless behind the proxy, at /paperless
{ config, ... }:
let
  aspects = config.modules.nixos;
in
{
  modules.nixos.paperless =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.paperless;
    in
    {
      imports = [ aspects.proxy ];

      options.my.paperless = {
        ocrLanguage = mkOption {
          type = types.str;
          default = "fra+kor+eng";
          description = "Tesseract languages, '+'-separated";
        };
        path = mkOption {
          type = types.str;
          default = "/paperless";
          description = "URL prefix";
        };
      };

      config = {
        services.paperless = {
          enable = true;
          address = "127.0.0.1";
          database.createLocally = true;
          configureTika = true;
          # else derived from OCR_LANGUAGE, and tesseract leaves the binary cache
          tesseractLanguages = null;
          settings = {
            PAPERLESS_OCR_LANGUAGE = cfg.ocrLanguage;
            PAPERLESS_TIME_ZONE = config.time.timeZone;
            PAPERLESS_FORCE_SCRIPT_NAME = cfg.path;
            PAPERLESS_STATIC_URL = "${cfg.path}/static/";

            # Caddy talks http
            PAPERLESS_PROXY_SSL_HEADER = [
              "HTTP_X_FORWARDED_PROTO"
              "https"
            ];
          };
        };

        # Grafana keeps 3000
        services.gotenberg.port = 3100;

        # DB migrations
        systemd.services.paperless-scheduler.serviceConfig.TimeoutStartSec = "10min";

        my.proxy.routes.paperless = {
          inherit (cfg) path;
          upstream = config.services.paperless.port;
        };

        services.prometheus.exporters = {
          postgres = {
            enable = true;
            listenAddress = config.my.monitoring.listenAddress;
            dataSourceName = "user=postgres-exporter database=paperless host=/run/postgresql sslmode=disable";
          };
          redis = {
            enable = true;
            listenAddress = config.my.monitoring.listenAddress;
            extraFlags = [ "--redis.addr=unix://${config.services.redis.servers.paperless.unixSocket}" ];
          };
        };

        services.postgresql.ensureUsers = [ { name = "postgres-exporter"; } ];
        systemd.services.postgresql-setup.script = lib.mkAfter ''
          psql -d postgres -v ON_ERROR_STOP=1 -c 'GRANT pg_monitor TO "postgres-exporter"'
        '';

        systemd.services.prometheus-redis-exporter.serviceConfig.SupplementaryGroups = [
          config.services.redis.servers.paperless.group
        ];

        my.monitoring.probes = [ "https://127.0.0.1${cfg.path}/accounts/login/" ];
      };
    };
}
