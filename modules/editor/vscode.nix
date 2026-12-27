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
            thenuprojectcontributors.vscode-nushell-lang
          ];
          userSettings = {
            "chat.disableAIFeatures" = true;

            "explorer.confirmDelete" = false;
            "explorer.confirmDragAndDrop" = false;
            "explorer.confirmPasteNative" = false;
            "git.enableSmartCommit" = true;

            "nix.enableLanguageServer" = true;
            "nix.serverPath" = lib.getExe pkgs.nixd;

            "nushellLanguageServer.nushellExecutablePath" = lib.getExe config.programs.nushell.package;

            "telemetry.telemetryLevel" = "off";

            "workbench.colorTheme" = "GitHub Dark";
            "workbench.startupEditor" = "none";

            "terminal.integrated.defaultProfile.osx" = "nushell";
            "terminal.integrated.profiles.osx".nushell =
              import ../shell/_login.nix lib
                config.programs.nushell.package;
          };
        };
      };
    };
}
