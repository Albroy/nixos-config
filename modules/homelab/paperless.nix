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

        my.proxy.routes.paperless = {
          inherit (cfg) path;
          upstream = config.services.paperless.port;
        };
      };
    };
}
