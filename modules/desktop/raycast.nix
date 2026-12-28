{
  flake.modules.darwin.raycast.system.defaults.CustomUserPreferences."com.raycast.macos" = {
    DisableAutomaticUpdates = true;
    ReplaceDefaultLauncher = true;
  };

  flake.modules.homeManager.raycast =
    { config, pkgs, ... }:
    {
      home.packages = [ pkgs.raycast ];

      launchd.agents.raycast = {
        enable = true;
        restartTriggers = [ pkgs.raycast ];
        config = {
          Program = "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/Raycast.app/Contents/MacOS/Raycast";
          RunAtLoad = true;
        };
      };
    };
}
