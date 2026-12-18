{
  modules.homeManager.shell =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        jq
        git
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
