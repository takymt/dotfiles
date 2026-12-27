{
  flake.modules.homeManager.devenv =
    { config, pkgs, ... }:
    let
      hook = pkgs.runCommand "devenv-hook.nu" { } ''
        ${config.programs.devenv.package}/bin/devenv hook nu > $out
      '';
    in
    {
      programs.devenv = {
        enable = true;
        enableNushellIntegration = false;
      };

      # Restore the standard integration when the hook skips non-project directories.
      # https://github.com/cachix/devenv/issues/3367
      programs.nushell.extraConfig = ''
        use ${./devenv.nu} guard-devenv
        let before_devenv = $env.config.hooks.pre_prompt
        source ${hook}
        guard-devenv $before_devenv
      '';
    };
}
