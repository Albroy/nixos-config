{
  modules.homeManager.shell =
    { config, lib, ... }:

    let
      fragments = [
        ./rc-head.sh
        ./less-termcap.sh
        ./aliases.sh
        ./functions.sh
        ./ssh-agent.sh
        ./rc-tail.sh
      ];
    in
    {
      programs.bash = {
        enable = true;

        historyControl = [
          "ignoredups"
          "ignorespace"
        ];
        historySize = 10000;
        historyFileSize = 10000;

        shellOptions = [
          "histappend"
          "checkwinsize"
        ];

        sessionVariables = {
          WORKSPACE = "${config.home.homeDirectory}/workspace/";
        };

        shellAliases = {
          sudo = "sudo ";
          reload = "history -a; export _RELOAD_DIR=$PWD; exec bash";

          ll = "ls -alF";
          la = "ls -A";
          l = "ls -CF";

          diffx = ''diff -Naur --no-dereference "--exclude=.git"'';

          gittags = "git tag | sort -rV | head -n5";

          myip = "dig +short myip.opendns.com @resolver1.opendns.com";
          path = ''echo -e ''${PATH//:/\\n}'';

          nix-switch = "sudo nixos-rebuild switch --option extra-experimental-features fetch-tree";
        };

        initExtra = lib.concatMapStringsSep "\n" builtins.readFile fragments;
      };

      home.sessionPath = [ "$HOME/.local/bin" ];

    };
}
