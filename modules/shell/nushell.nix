{
  flake.modules.homeManager.nushell = _: {
    programs.nushell = {
      enable = true;
      settings = {
        show_banner = false;
        edit_mode = "emacs";
        rm.always_trash = true;
        highlight_resolved_externals = true;

        completions = {
          algorithm = "fuzzy";
          sort = "smart";
        };

        abbreviations = {
          k = "kubectl";
          g = "git";
          ga = "git add";
          gaa = "git add --all";
          gb = "git branch";
          gbvv = "git branch -vv";
          gc = "git commit";
          gcm = "git commit -m";
          gco = "git checkout";
          gcb = "git checkout -b";
          gd = "git diff";
          gds = "git diff --staged";
          gf = "git fetch";
          gl = "git log --oneline -20";
          gm = "git merge";
          gp = "git push";
          gpl = "git pull";
          gcp = "git cherry-pick";
          grb = "git rebase";
          grba = "git rebase --abort";
          grbc = "git rebase --continue";
          grbi = "git rebase -i";
          grh = "git reset";
          grs = "git restore";
          grv = "git remote -v";
          gs = "git status";
          gsh = "git show";
          gss = "git stash push -u";
          gsp = "git stash pop";
          gwt = "git worktree";
        };

        history = {
          file_format = "sqlite";
          isolation = true;
          max_size = 100000;
          sync_on_enter = true;
          ignore_space_prefixed = true;
        };
      };

      shellAliases = {
        ll = "ls -l";
        la = "ls -la";
        vi = "nvim";
        vim = "nvim";
        grt = "cd (git rev-parse --show-toplevel)";
      };
    };
  };
}
