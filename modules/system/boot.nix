{
  modules.nixos.system = {
    boot = {
      kernelParams = [
        "delayacct"
      ];
      loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };
    };
  };
}
