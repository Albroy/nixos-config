# pkgs.unstable.<pkg> and pkgs.shellApp, also available in HM(useGlobalPkgs).
{ inputs, ... }:

{
  modules.nixos.base = {
    nixpkgs.config.allowUnfree = true;

    nixpkgs.overlays = [
      (final: prev: {
        shellApp = import ./_shell-app final;

        unstable = import inputs.nixpkgs-unstable.outPath {
          system = prev.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      })
    ];
  };
}
