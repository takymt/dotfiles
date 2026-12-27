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

      # https://github.com/cachix/devenv/issues/3367
      programs.nushell.extraConfig = ''
        let previous_hooks = $env.config.hooks.pre_prompt
        source ${hook}

        def has-devenv-project [] {
          mut dir = $env.PWD
          loop {
            if ($dir | path join devenv.nix | path exists) { return true }
            let parent = ($dir | path dirname)
            if $parent == $dir { return false }
            $dir = $parent
          }
        }

        # Replace only the registration added by the generated hook.
        $env.config.hooks.pre_prompt = ($previous_hooks | append {||
          if ("DEVENV_ROOT" in $env) or (has-devenv-project) {
            _devenv_hook
          } else {
            $env._DEVENV_HOOK_ACTIVATED = ""
            $env._DEVENV_HOOK_UNTRUSTED = ""
          }
        })
      '';
    };
}
