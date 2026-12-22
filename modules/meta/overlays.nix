{ inputs, ... }:

{
  modules.nixos.base = {
    nixpkgs.config.allowUnfree = true;

    nixpkgs.overlays = [
      (final: prev: {
        shellApp = import ./_shell-app final;
        fzfPicker = import ./_experimental/fzf-picker final;

        unstable = import inputs.nixpkgs-unstable.outPath {
          system = prev.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      })
    ];
  };
}
