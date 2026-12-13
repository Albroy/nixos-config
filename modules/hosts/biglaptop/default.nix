{ inputs, config, ... }:

let
  aspects = config.modules.nixos;
in
{
  modules.nixos.biglaptop = {
    imports = [
      ./_hardware-configuration.nix
    ]
    ++ (with aspects; [
      base
      system
      desktop
      shell
      dev
      apps
      alb
    ]);

    networking.hostName = "biglaptop";
    system.stateVersion = "26.11";
  };

  my.gaming.gpuFilter = "Intel";

  #   nix-build -A nixosConfigurations.biglaptop.config.system.build.toplevel
  nixosConfigurations.biglaptop = import (inputs.nixpkgs.outPath + "/nixos/lib/eval-config.nix") {
    system = null;
    modules = [ aspects.biglaptop ];
  };
}
