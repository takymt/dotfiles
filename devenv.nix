# Dev environment for this repo. The Mac's own configuration lives in flake.nix.
{ pkgs, ... }:
let
  command = name: description: {
    exec = ''exec nu "$DEVENV_ROOT/scripts/commands.nu" ${name} "$@"'';
    inherit description;
  };
in
{
  packages = [ pkgs.nushell ];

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

  git-hooks.hooks.conventional-commit = {
    enable = true;
    stages = [ "commit-msg" ];
    entry = "${pkgs.nushell}/bin/nu scripts/commit-msg.nu";
  };

  tasks = {
    "check:format".exec = "treefmt --ci";
    "check:nu" = {
      package = pkgs.nushell;
      exec = ''
        for file in (glob ($env.DEVENV_ROOT | path join **/*.nu)) {
          print $file
          nu-check --debug $file
        }
      '';
    };
    "check:nix".exec = ''nix eval --raw "$DEVENV_ROOT#darwinConfigurations.mac.system.drvPath"'';
  };

  scripts = {
    dot-check = command "check" "Check formatting, lint and evaluate the flake";
    dot-diff = command "diff" "Build and show changes against the current generation";
    dot-audit = command "audit" "List what lives outside this configuration";
    dot-switch = command "switch" "Review changes, then activate";
    dot-rollback = command "rollback" "Go back one generation";
    dot-update = command "update" "Update flake.lock and devenv.lock, or only the named flake inputs";
  };
}
