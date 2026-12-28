{
  flake.modules.homeManager.starship =
    { config, pkgs, ... }:
    {
      programs.starship = {
        enable = true;
        enableNushellIntegration = false;
      };

      xdg.dataFile."nushell/vendor/autoload/starship.nu" = {
        force = true;
        source = pkgs.runCommand "starship.nu" { } ''
          export HOME="$TMPDIR"
          ${config.programs.starship.package}/bin/starship init nu > "$out"
        '';
      };
    };
}
