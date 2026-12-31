{
  flake.modules.homeManager.default-browser =
    { lib, ... }:
    let
      bundleId = "com.google.Chrome";
    in
    {
      home.activation.defaultBrowser = lib.hm.dag.entryAfter [ "copyApps" ] ''
        run /usr/bin/swift ${./set-default-browser.swift} ${bundleId} \
          || warnEcho "Could not set ${bundleId} as the default browser"
      '';
    };
}
