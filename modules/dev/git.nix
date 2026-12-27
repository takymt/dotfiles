{ config, ... }:
let
  inherit (config.dotfiles.user) email;
in
{
  flake.modules.homeManager.git =
    { pkgs, ... }:
    {
      programs = {
        git = {
          enable = true;

          signing = {
            format = "ssh";
            key = "~/.ssh/id_ed25519.pub";
            signByDefault = true;
            allowedSigners = ''
              ${email} namespaces="git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK+tmOp2Y7POszsX1+lBrpHoRfg1cpQEjTLKGmQzo5Wr
            '';
          };

          ignores = [
            ".DS_Store"
            "__MACOSX/"
            "._*"

            "*.swp"
            "*.swo"
            "*~"

            ".devenv/"

            "CLAUDE.local.md"
            ".claude/settings.local.json"
          ];

          settings = {
            user = {
              name = "takymt";
              inherit email;
              useConfigOnly = true;
            };

            credential.helper = "osxkeychain";

            column.ui = "auto";
            branch.sort = "-committerdate";
            tag.sort = "-version:refname";
            status.compareBranches = "@{upstream} @{push}";

            init.defaultBranch = "main";

            diff = {
              algorithm = "histogram";
              colorMoved = "zebra";
              mnemonicPrefix = true;
              context = 5;
              interHunkContext = 3;
            };

            remote.pushDefault = "origin";
            push.autoSetupRemote = true;
            pull.ff = "only";

            fetch = {
              prune = true;
              followRemoteHEAD = "warn";
              parallel = 0;
            };

            help.autocorrect = "prompt";
            commit.verbose = true;

            merge.conflictStyle = "zdiff3";
            rerere.enabled = true;

            rebase = {
              autoSquash = true;
              autoStash = true;
              missingCommitsCheck = "error";
              instructionFormat = "%s [%an]";
            };

            hook = {
              checkDiff = {
                event = "pre-commit";
                command = "git diff --cached --check";
              };

              gitleaks = {
                event = "pre-commit";
                command = "${pkgs.gitleaks}/bin/gitleaks git --pre-commit --staged --redact --no-banner --log-level warn --verbose";
              };
            };

            core = {
              quotePath = false;
              fsmonitor = true;
              untrackedCache = true;
            };
          };
        };

        gh.enable = true;
      };
    };
}
