{
  flake.modules.darwin.raycast.system.defaults.CustomUserPreferences."com.raycast.macos" = {
    DisableAutomaticUpdates = true;
    ReplaceDefaultLauncher = true;
  };

  flake.modules.homeManager.raycast =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      quicklinks = lib.importJSON ./quicklinks.json;
      context = lib.escapeURL (builtins.toJSON quicklinks);
      importURL = "raycast://extensions/raycast/quicklinks/import-quicklinks?context=${context}";
    in
    {
      home.packages = [ pkgs.raycast ];

      xdg.configFile."raycast/quicklinks.json" = {
        source = ./quicklinks.json;
        onChange = ''
          /usr/bin/open ${lib.escapeShellArg importURL} \
            || warnEcho "Could not open Raycast Quicklinks import"
        '';
      };

      launchd.agents.raycast = {
        enable = true;
        restartTriggers = [ pkgs.raycast ];
        config = {
          ProgramArguments = [
            "/usr/bin/open"
            "-g"
            "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/Raycast.app"
          ];
          RunAtLoad = true;
        };
      };
    };
}
