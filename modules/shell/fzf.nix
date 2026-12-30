{
  flake.modules.homeManager.fzf.programs.fzf = {
    enable = true;
    fileWidget = {
      command = "fd --hidden --exclude .git --print0";
      options = [ "--read0" ];
    };
  };
}
