# Each modules.homeManager.X is added to home-manager.sharedModules by modules.nixos.X,
{
  inputs,
  config,
  lib,
  ...
}:

{
  flake-file.inputs.home-manager = {
    url = "git+https://github.com/nix-community/home-manager?ref=release-26.11&shallow=1";
    flake = false;
  };

  modules.nixos = {
    base = {
      imports = [ "${inputs.home-manager}/nixos" ];
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
      };
    };
  }
  // lib.mapAttrs (_: hmModule: {
    home-manager.sharedModules = [ hmModule ];
  }) (config.modules.homeManager or { });
}
