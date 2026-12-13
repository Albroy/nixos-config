{ inputs, ... }:

{
  modules.nixos.system = {
    nix.settings.experimental-features = [ "fetch-tree" ];

    nix.channel.enable = false;
    nix.nixPath = [
      "nixpkgs=${inputs.nixpkgs.outPath}"
      "nixos-config=/etc/nixos/configuration.nix"
    ];
  };
}
