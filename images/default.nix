# nix-build images  ->  result/iso/nixos-<version>-x86_64-linux.iso
let
  nixpkgs = (import ../unflake.nix).nixpkgs;
in
(import (nixpkgs.outPath + "/nixos/lib/eval-config.nix") {
  system = "x86_64-linux";
  modules = [ ./iso.nix ];
}).config.system.build.isoImage
