{
  flake.modules.homeManager.google-chrome =
    { lib, pkgs, ... }:
    let
      chromeId = "com.google.Chrome";
      webApps = import ./_web-apps.nix;
      webAppId = name: lib.replaceStrings [ " " ] [ "-" ] (lib.toLower name);

      buildMacOSLauncher =
        {
          appName,
          bundleId,
          command,
        }:
        let
          plist = pkgs.writeText "Info.plist" (
            lib.generators.toPlist { escape = true; } {
              CFBundleName = appName;
              CFBundleIdentifier = bundleId;
              CFBundlePackageType = "APPL";
              CFBundleExecutable = "launch";
              CFBundleVersion = "1";
              LSUIElement = true;
            }
          );
          script = pkgs.writeShellScript bundleId ''
            exec ${lib.escapeShellArgs command}
          '';
        in
        pkgs.runCommand bundleId { } ''
          contents="$out/Applications/"${lib.escapeShellArg "${appName}.app/Contents"}
          mkdir -p "$contents/MacOS"
          cp ${script} "$contents/MacOS/launch"
          cp ${plist} "$contents/Info.plist"
        '';
    in
    {
      programs.google-chrome.enable = true;

      home.packages = map (
        app:
        buildMacOSLauncher {
          inherit (app) appName;
          bundleId = "local.webapp.${webAppId app.appName}";
          command = [
            "/usr/bin/open"
            "-nb"
            chromeId
            "--args"
            "--no-first-run"
            "--no-default-browser-check"
            "--focus=${app.origin}/*"
            app.url
          ];
        }
      ) webApps;
    };
}
