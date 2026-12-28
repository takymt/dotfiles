{
  flake.modules.darwin.macos =
    { config, pkgs, ... }:
    let
      inherit (config.users.users.${config.system.primaryUser}) home;
    in
    {
      fonts.packages = [ pkgs.nerd-fonts.hack ];
      security.pam.services.sudo_local.touchIdAuth = true;
      time.timeZone = "America/New_York";

      system.defaults = {
        dock = {
          autohide = true;
          orientation = "left";
          show-recents = false;
          wvous-br-corner = 1; # Turns off Quick Note in the bottom-right corner.
        };
        finder = {
          FXDefaultSearchScope = "SCcf"; # current folder
          FXPreferredViewStyle = "Nlsv"; # list
          ShowPathbar = true;
          _FXSortFoldersFirst = true;
        };
        screencapture.location = "${home}/Pictures/Screenshots";
        trackpad.Clicking = true;
        WindowManager = {
          EnableStandardClickToShowDesktop = false;
          EnableTilingByEdgeDrag = false;
          EnableTopTilingByEdgeDrag = false;
        };
        NSGlobalDomain = {
          AppleInterfaceStyle = "Dark";
          ApplePressAndHoldEnabled = false;
          AppleShowAllExtensions = true;
          NSAutomaticCapitalizationEnabled = false;
          NSAutomaticDashSubstitutionEnabled = false;
          NSAutomaticPeriodSubstitutionEnabled = false;
          NSAutomaticQuoteSubstitutionEnabled = false;
          "com.apple.trackpad.scaling" = 0.6875;
        };
        CustomUserPreferences.NSGlobalDomain = {
          AppleICUForce12HourTime = true;
          NSConvolutionOverride1 = 0.01; # window corner radius (0 is ignored)
        };
      };

      # Energy Mode: Automatic
      system.activationScripts.postActivation.text = ''
        /usr/bin/pmset -a lowpowermode 0
      '';

      power.sleep = {
        display = 10;
        computer = 60;
      };
    };

  flake.modules.homeManager.macos =
    { lib, ... }:
    let
      # "Move focus to next window" on Option+Tab.
      nextWindow = lib.generators.toPlist { escape = true; } {
        enabled = true;
        value = {
          type = "standard";
          parameters = [
            65535 # non-character key
            48 # tab
            524288 # option
          ];
        };
      };
    in
    {
      home.file."Pictures/Screenshots/.keep".text = "";

      # Keep other shortcuts intact until Home Manager supports per-key dictionary updates.
      home.activation.nextWindowShortcut = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 27 ${lib.escapeShellArg nextWindow}
      '';
    };
}
