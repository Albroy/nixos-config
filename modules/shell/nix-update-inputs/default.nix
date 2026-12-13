{
  modules.homeManager.shell =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "nix-update-inputs";
          # nix itself comes from the system, not pinned here.
          runtimeInputs = with pkgs; [
            gnugrep
            gnused
            git
          ];
          text = builtins.readFile ./nix-update-inputs.sh;
        })
      ];
    };
}
