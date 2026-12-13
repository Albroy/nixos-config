{ inputs, ... }:

{
  flake-file.inputs.nur = {
    url = "git+https://github.com/nix-community/NUR?shallow=1";
    flake = false;
  };

  modules.nixos.apps = {
    nixpkgs.overlays = [
      (final: prev: {
        nur = import inputs.nur.outPath { nurpkgs = prev; };
      })
    ];
  };

  modules.homeManager.apps =
    { pkgs, ... }:

    {
      programs.firefox = {
        enable = true;

        languagePacks = [ "fr" ];

        profiles.default = {
          id = 0;
          name = "Default";

          extensions = {
            packages = with pkgs.nur.repos.rycee.firefox-addons; [
              ublock-origin
              privacy-badger
              foxyproxy-standard
            ];
          };

          settings = {
            "extensions.autoDisableScopes" = 0;

            "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";
            "ui.systemUsesDarkTheme" = 1;
            "layout.css.prefers-color-scheme.content-override" = 2;

            "browser.tabs.warnOnClose" = false;
            "browser.aboutConfig.showWarning" = false;
          };
        };
      };
    };
}
