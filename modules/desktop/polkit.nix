{
  modules.homeManager.desktop =
    { lib, pkgs, ... }:
    {
      services.hyprpolkitagent.enable = true;

      home.activation.restartPolkitAgent = lib.hm.dag.entryAfter [ "reloadSystemd" ] ''
        run ${pkgs.systemd}/bin/systemctl --user try-restart hyprpolkitagent.service || true
      '';
    };
}
