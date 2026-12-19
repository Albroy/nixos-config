{ inputs, config, ... }:

let
  aspects = config.modules.nixos;
in
{
  modules.nixos.biglaptop =
    { pkgs, ... }:
    {
      imports = with aspects; [
        base
        system
        desktop
        shell
        dev
        apps
        alb
        homelab-client
      ];

      hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
      environment.systemPackages = [ pkgs.libva-utils ];

      # Goodix 27c6:550a: unsupported by libfprint
      services.fprintd = {
        enable = true;
        tod.enable = true;
        tod.driver = pkgs.libfprint-2-tod1-goodix-550a;
      };

      networking.hostName = "biglaptop";
      system.stateVersion = "26.11";
    };

  my.gaming.gpuFilter = "Intel";

  #   nix-build -A nixosConfigurations.biglaptop.config.system.build.toplevel
  nixosConfigurations.biglaptop = import (inputs.nixpkgs.outPath + "/nixos/lib/eval-config.nix") {
    system = null;
    modules = [
      aspects.biglaptop
      ../../../hardware-configuration.nix
    ];
  };
}
