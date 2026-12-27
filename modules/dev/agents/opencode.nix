{ lib, ... }:
let
  base = import ./_base.nix;
  rule = action: resource: effect: { inherit action resource effect; };
  denyAccess =
    path:
    let
      pattern = lib.replaceStrings [ "/**/" "~/" ] [ "*" "*/" ] path;
      suffix = lib.optionalString (lib.hasSuffix "/" path) "*";
    in
    rule "tool.use" "read:${pattern}${suffix}" "deny";
in
{
  flake.modules.homeManager.opencode.programs.opencode = {
    enable = true;
    inherit (base) context;

    cli.theme.name = "tokyonight";

    settings = {
      model = "claude-agent/opus";
      update = "disable";
      share = "disabled";

      permissions = [
        (rule "edit" "/*" "ask")
        (rule "shell" "git push *" "ask")
        (rule "shell" "rm *" "ask")
        (rule "shell" "sudo *" "ask")
      ];
      policies = map denyAccess base.sensitivePaths;
    };
  };
}
