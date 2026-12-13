{
  modules.homeManager.dev = { pkgs, ... }: {
    home.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      extraPackages = with pkgs; [
        alejandra
        fd
        nixd
        ripgrep
        bash-language-server
        lua-language-server
        pyright
        terraform-ls
        vscode-langservers-extracted
        yaml-language-server
        statix
      ];
      plugins = with pkgs.vimPlugins; [
        grug-far-nvim
        which-key-nvim

        tokyonight-nvim

        neo-tree-nvim
        nui-nvim
        barbar-nvim

        fzf-lua
        plenary-nvim

        vim-ruby
        nvim-autopairs
        vim-tmux-navigator
        markdown-preview-nvim

        lazygit-nvim
        gitsigns-nvim

        nvim-treesitter.withAllGrammars
        nvim-lspconfig
        nvim-cmp
        cmp-buffer
        cmp-cmdline
        cmp-nvim-lsp
        cmp-path
        luasnip
        cmp_luasnip
        friendly-snippets

        mini-nvim
      ];
      initLua = (builtins.readFile ./init.lua);
    };
    xdg.configFile."nvim/lua".source = ./lua;
  };
}
