# https://github.com/yuki-yano/zeno.zsh
{
  flake.modules.homeManager.zeno =
    { config, pkgs, ... }:
    {
      programs.zsh.initContent = ''
        export ZENO_HOME="${config.xdg.configHome}/zeno"

        # Dependencies are already vendored in the package
        export ZENO_DISABLE_EXECUTE_CACHE_COMMAND=1

        # Never run .zeno/*.ts from whatever repository we happen to be in
        export ZENO_DISABLE_AUTOMATIC_WORKSPACE_LOOKUP=1

        source ${pkgs.zeno-zsh}/share/zeno-zsh/zeno.zsh
        zeno-bind-default-keys
      '';
    };
}
