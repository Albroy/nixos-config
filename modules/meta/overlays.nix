# pkgs.unstable.<pkg>, also available in HM(useGlobalPkgs).
{ inputs, ... }:

{
  modules.nixos.base = {
    nixpkgs.config.allowUnfree = true;

    nixpkgs.overlays = [
      (final: prev: {
        unstable = import inputs.nixpkgs-unstable.outPath {
          system = prev.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      })
    ];
  };
}
