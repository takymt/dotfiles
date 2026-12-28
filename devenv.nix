# Dev environment for this repo. The Mac's own configuration lives in flake.nix.
{ pkgs, ... }:
let
  command = name: description: {
    exec = ''exec nu "$DEVENV_ROOT/scripts/commands.nu" ${name} "$@"'';
    inherit description;
  };
in
{
  packages = [
    pkgs.gitleaks
    pkgs.nushell
    pkgs.vulnix
  ];

  treefmt = {
    enable = true;
    config.programs = {
      nixfmt.enable = true;
      deadnix.enable = true;
      statix.enable = true;
    };
    # Switch to programs.nufmt.enable once treefmt-nix ships the formatter.
    # https://github.com/numtide/treefmt-nix/pull/510
    config.settings.formatter.nufmt = {
      command = "${pkgs.nufmt}/bin/nufmt";
      includes = [ "*.nu" ];
    };
  };

  git-hooks.hooks = {
    treefmt.enable = true;
    actionlint.enable = true;
    zizmor.enable = true;
    gitleaks.enable = true;
    check-diff = {
      enable = true;
      entry = "git diff --cached --check";
      pass_filenames = false;
    };
    check-nu = {
      enable = true;
      files = "\\.nu$";
      entry = "${pkgs.nushell}/bin/nu scripts/check-nu.nu";
    };
    conventional-commit = {
      enable = true;
      stages = [ "commit-msg" ];
      entry = "${pkgs.nushell}/bin/nu scripts/commit-msg.nu";
    };
  };

  # This repo's gitleaks hook replaces the global one from modules/dev/git.nix.
  enterShell = ''git -C "$DEVENV_ROOT" config set --local hook.gitleaks.enabled false'';

  tasks = {
    "bench:startup".exec = ''nu "$DEVENV_ROOT/scripts/bench.nu" startup'';
    "bench:prompt".exec = ''nu "$DEVENV_ROOT/scripts/bench.nu" prompt'';
    "bench:command".exec = ''nu "$DEVENV_ROOT/scripts/bench.nu" command'';
    "bench:devenv".exec = ''nu "$DEVENV_ROOT/scripts/bench.nu" devenv'';
    "bench:environment".exec = ''nu "$DEVENV_ROOT/scripts/bench.nu" environment'';
    "check:format".exec = "treefmt --ci";
    "check:nu".exec = ''nu "$DEVENV_ROOT/scripts/check-nu.nu"'';
    "check:secrets".exec = ''gitleaks git --redact --no-banner "$DEVENV_ROOT"'';
    "check:nix".exec = ''nix eval --raw "$DEVENV_ROOT#darwinConfigurations.mac.system.drvPath"'';
  };

  scripts = {
    dot-check = command "check" "Check formatting, lint and evaluate the flake";
    dot-diff = command "diff" "Build and show changes against the current generation";
    dot-audit = command "audit" "List what lives outside this configuration";
    dot-vulns = command "vulns" "List known vulnerabilities in the active system";
    dot-switch = command "switch" "Review changes, then activate";
    dot-rollback = command "rollback" "Go back one generation";
    dot-update = command "update" "Update flake.lock and devenv.lock, or only the named flake inputs";
  };
}
