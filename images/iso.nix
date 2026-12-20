{ lib, pkgs, modulesPath, ... }:
let
  # Fb
  snapshot = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.gitTracked ../.;
  };

  n-install = import ../modules/meta/_shell-app pkgs {
    name = "n-install";
    runtimeInputs = with pkgs; [
      coreutils
      gawk
      curl
      git
      networkmanager
      parted
      util-linux
      dosfstools
      e2fsprogs
      systemd
      nix
      nixos-install-tools
      openssl
    ];
    runtimeEnv = {
      REPO = "https://github.com/Albroy/nixos-config.git";
      SNAPSHOT = "${snapshot}";
    };
    text = builtins.readFile ./n-install.sh;
  };
in
{
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

  # nixos-custom-<version>-x86_64-linux.iso
  isoImage.edition = lib.mkForce "custom";

  console.keyMap = "fr";

  environment.systemPackages = [
    n-install
    pkgs.git
  ];
}
