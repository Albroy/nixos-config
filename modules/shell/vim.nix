{
  modules.nixos.shell = {
    programs.vim = {
      enable = true;
      defaultEditor = true;
    };
  };

  modules.homeManager.shell.home.file.".vimrc".text = ''
    set number relativenumber
  '';
}
