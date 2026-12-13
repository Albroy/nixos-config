# Base inputs. Feature-specific inputs live in their feature module.
{ inputs, ... }:
{
  imports = [ inputs.flake-file.flakeModules.unflake ];

  flake-file.inputs = {
    nixpkgs = {
      url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";
      flake = false;
    };
    flake-file.url = "git+https://github.com/denful/flake-file?shallow=1";
    import-tree.url = "git+https://github.com/vic/import-tree?shallow=1";
    nixpkgs-unstable = {
      url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
      flake = false;
    };
  };
}
