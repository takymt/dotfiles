{
  flake.modules.homeManager.vscode =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.vscode = {
        enable = true;
        mutableExtensionsDir = false;
        profiles.default = {
          enableUpdateCheck = false;
          enableExtensionUpdateCheck = false;
          extensions = with pkgs.vscode-extensions; [
            github.github-vscode-theme
            jnoortheen.nix-ide
            leanprover.lean4
          ];
          userSettings = {
            "chat.disableAIFeatures" = true;

            "explorer.confirmDelete" = false;
            "explorer.confirmDragAndDrop" = false;
            "explorer.confirmPasteNative" = false;
            "git.enableSmartCommit" = true;

            "nix.enableLanguageServer" = true;
            "nix.serverPath" = lib.getExe pkgs.nixd;

            "telemetry.telemetryLevel" = "off";

            "workbench.colorTheme" = "GitHub Dark";
            "workbench.startupEditor" = "none";

            "terminal.integrated.defaultProfile.osx" = "nushell";
            "terminal.integrated.profiles.osx".nushell = {
              path = "/bin/zsh";
              args = [
                "-l"
                "-c"
                "exec ${lib.getExe config.programs.nushell.package}"
              ];
            };
          };
        };
      };
    };
}
