{
  modules.homeManager.dev = {
    programs.lazygit = {
      enable = true;

      # Tokyo Night "night" palette, same as the Neovim colorscheme (lua/theme.lua).
      settings.gui = {
        nerdFontsVersion = "3";
        theme = {
          activeBorderColor = [
            "#ff9e64"
            "bold"
          ];
          inactiveBorderColor = [ "#27a1b9" ];
          searchingActiveBorderColor = [
            "#ff9e64"
            "bold"
          ];
          optionsTextColor = [ "#7aa2f7" ];
          selectedLineBgColor = [ "#283457" ];
          inactiveViewSelectedLineBgColor = [ "#292e42" ];
          cherryPickedCommitFgColor = [ "#7aa2f7" ];
          cherryPickedCommitBgColor = [ "#bb9af7" ];
          markedBaseCommitFgColor = [ "#7aa2f7" ];
          markedBaseCommitBgColor = [ "#e0af68" ];
          unstagedChangesColor = [ "#db4b4b" ];
          defaultFgColor = [ "#c0caf5" ];
        };
      };
    };
  };
}
