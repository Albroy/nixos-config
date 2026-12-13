{
  modules.homeManager.shell =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        jq
        yq
        ripgrep
        tree
        curl
        btop
        nixfmt
        iotop
        tldr
      ];
    };
}
