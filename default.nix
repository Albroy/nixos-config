let
  outputs =
    inputs:
    let
      lib = import (inputs.nixpkgs.outPath + "/lib");
    in
    (lib.evalModules {
      modules = [ (inputs.import-tree ./modules) ];
      specialArgs = { inherit inputs; };
    }).config;
in
import ./unflake.nix outputs
