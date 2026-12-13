{
  modules.homeManager.shell =
    { pkgs, ... }:
    {
      programs.fzf = {
        enable = true;
        package = pkgs.unstable.fzf;
        enableBashIntegration = true;
      };
    };
}
