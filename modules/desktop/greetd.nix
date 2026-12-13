{
  modules.nixos.desktop =
    { pkgs, ... }:
    {
      # Password at login: it unlocks the keyring, a fingerprint does not.
      security.pam.services.greetd.fprintAuth = false;

      services.greetd = {
        enable = true;
        settings = {
          default_session = {
            command = "${pkgs.tuigreet}/bin/tuigreet --cmd start-hyprland";
            user = "greeter";
          };
        };
      };
    };
}
