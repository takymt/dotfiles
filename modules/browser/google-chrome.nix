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
          icon,
          command,
        }:
        let
          plist = pkgs.writeText "Info.plist" (
            lib.generators.toPlist { escape = true; } {
              CFBundleName = appName;
              CFBundleIdentifier = bundleId;
              CFBundlePackageType = "APPL";
              CFBundleExecutable = "launch";
              CFBundleIconFile = "icon";
              CFBundleVersion = "1";
              LSUIElement = true;
            }
          );
          script = pkgs.writeShellScript bundleId ''
            exec ${lib.escapeShellArgs command}
          '';
        in
        pkgs.runCommand bundleId
          {
            nativeBuildInputs = [
              pkgs.libicns
              pkgs.librsvg
            ];
          }
          ''
            contents="$out/Applications/"${lib.escapeShellArg "${appName}.app/Contents"}
            mkdir -p "$contents/MacOS" "$contents/Resources"
            cp ${script} "$contents/MacOS/launch"
            cp ${plist} "$contents/Info.plist"
            for size in 16 32 128 256 512 1024; do
              rsvg-convert -w $size -h $size ${icon} -o $size.png
            done
            png2icns "$contents/Resources/icon.icns" *.png
          '';
    in
    {
      programs.google-chrome.enable = true;

      home.packages = map (
        app:
        buildMacOSLauncher {
          inherit (app) appName;
          bundleId = "local.webapp.${webAppId app.appName}";
          icon = "${pkgs.whitesur-icon-theme.src}/src/apps/scalable/${app.icon}.svg";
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
