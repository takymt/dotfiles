{ lib, ... }:
let
  base = import ./_base.nix;
in
{
  flake.modules.homeManager.codex.programs.codex = {
    enable = true;
    inherit (base) context;

    # The ChatGPT desktop app also writes to config.toml.
    mutableSettings = true;
    settings = {
      model_reasoning_effort = "medium";
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      default_permissions = "dev";
      permissions.dev = {
        extends = ":workspace";
        filesystem = lib.genAttrs (map (lib.removeSuffix "/") base.sensitivePaths) (_: "deny");
      };
    };
  };
}
