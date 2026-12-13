{
  modules.nixos.system = {
    boot = {
      kernelParams = [
        "delayacct"
      ];
      loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 10;
        };
        efi.canTouchEfiVariables = true;
      };
    };
  };
}
