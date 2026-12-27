{ inputs, ... }:
{
  flake.modules.darwin.rex =
    { config, lib, ... }:
    let
      homeConfig = config.home-manager.users.${config.system.primaryUser};
      loginShell = "/bin/zsh";
      interactiveShell = lib.getExe homeConfig.programs.nushell.package;
    in
    {
      system.defaults.CustomUserPreferences."com.superlogical.rex" = {
        "Workspace.terminalStartupCommand" = ''${loginShell} -l -c "exec ${interactiveShell}"'';
        "rex.client.remoteControl" = true;
      };
    };

  flake.modules.homeManager.rex =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        config = ''
          rex.bind("cmd+shift+space", "client.visibility.toggle")
        '';
      };
      home.packages = [ pkgs.rex-terminal ];

      programs.nushell.extraConfig = lib.mkAfter ''
        if ($env.REX_BIN_DIR? | is-not-empty) {
          $env.PATH = ($env.PATH | prepend $env.REX_BIN_DIR | uniq)
        }
      '';
    };
}
