{
  flake.modules.homeManager.ghq =
    { config, pkgs, ... }:
    {
      home.packages = [ pkgs.ghq ];
      programs.git.settings.ghq.root = "${config.home.homeDirectory}/repos";

      programs.nushell.extraConfig = ''
        def --env cdrepo [] {
          let repo = (ghq list | lines | input list --fuzzy "Repository")
          if $repo != null { cd (ghq root | path join $repo) }
        }

        $env.config.keybindings ++= [
          {
            name: cdrepo
            modifier: control
            keycode: char_g
            mode: [emacs vi_normal vi_insert]
            event: { send: executehostcommand, cmd: cdrepo }
          }
        ]
      '';
    };
}
