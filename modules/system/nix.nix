{ inputs, config, ... }:

{
  modules.nixos.system = {
    nix.settings.experimental-features = [ "fetch-tree" ];
    nix.settings.allowed-users = [ config.my.user.name ];

    nix.channel.enable = false;
    nix.nixPath = [
      "nixpkgs=${inputs.nixpkgs.outPath}"
      "nixos-config=/etc/nixos/configuration.nix"
    ];
  };
}
