{
  flake.modules.darwin.raycast.system.defaults.CustomUserPreferences."com.raycast.macos" = {
    DisableAutomaticUpdates = true;
    ReplaceDefaultLauncher = true;
  };

  flake.modules.homeManager.raycast =
    { config, pkgs, ... }:
    {
      home.packages = [ pkgs.raycast ];

      xdg.configFile."raycast/quicklinks.json".source = ./quicklinks.json;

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
