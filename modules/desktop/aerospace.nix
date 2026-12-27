{ lib, ... }:
let
  inherit (import ./_workspaces.nix) ids definitions persistent;
  bindEach =
    prefix: command: lib.genAttrs' ids (w: lib.nameValuePair "${prefix}-${w}" "${command} ${w}");
  assignApps =
    workspace:
    map (app: {
      "if" = "test %{app-bundle-id} = ${app}";
      run = "move-node-to-workspace ${workspace}";
    }) (definitions.${workspace}.apps or [ ]);

in
{
  flake.modules.homeManager.aerospace =
    { config, lib, ... }:
    {
      programs.aerospace = {
        enable = true;
        launchd = {
          enable = true;
          keepAlive = false;
        };
        settings = {
          config-version = 2;
          persistent-workspaces = persistent;
          on-window-detected = lib.concatMap assignApps ids;
          mode.main.binding = {
            alt-h = "focus left";
            alt-j = "focus down";
            alt-k = "focus up";
            alt-l = "focus right";
            alt-shift-h = "move left";
            alt-shift-j = "move down";
            alt-shift-k = "move up";
            alt-shift-l = "move right";
            alt-minus = "resize smart -50";
            alt-equal = "resize smart +50";
            alt-slash = "layout tiles horizontal vertical";
            alt-comma = "layout accordion horizontal vertical";
            alt-shift-semicolon = "mode service";
          }
          // bindEach "alt" "workspace"
          // bindEach "alt-shift" "move-node-to-workspace";
          mode.service.binding = {
            esc = [
              "reload-config"
              "mode main"
            ];
            r = [
              "flatten-workspace-tree"
              "mode main"
            ];
            f = [
              "layout floating tiling"
              "mode main"
            ];
          };
        };
      };

      # Start the copy that Finder opens; a second path would run a second AeroSpace.
      launchd.agents.aerospace.restartTriggers = [ config.programs.aerospace.package ];
      launchd.agents.aerospace.config.Program =
        lib.mkForce "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/AeroSpace.app/Contents/MacOS/AeroSpace";
    };
}
