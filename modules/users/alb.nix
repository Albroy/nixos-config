{ config, ... }:

let
  user = config.my.user;
in
{
  my.user = {
    name = "alb";
    gitName = "Albroy";
    email = "94757950+Albroy@users.noreply.github.com";
    gitSigning = true;
    signingKeyPath = "/home/alb/.ssh/id_ed25519.pub";
  };

  modules.nixos.alb = {
    users.users.${user.name} = {
      isNormalUser = true;
      description = user.name;
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
    };

    home-manager.users.${user.name} = {
      home.username = user.name;
      home.homeDirectory = "/home/${user.name}";
      home.stateVersion = "26.11";
      programs.home-manager.enable = true;
    };
  };
}
