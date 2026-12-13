{ lib, ... }:

{
  # modules.<class>.<aspect>: definitions from several files are merged.
  options.modules = lib.mkOption {
    description = "Dendritic modules by class and aspect";
    default = { };
    type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.deferredModule);
  };

  options.nixosConfigurations = lib.mkOption {
    description = "NixOS configurations";
    default = { };
    type = lib.types.lazyAttrsOf lib.types.raw;
  };
}
