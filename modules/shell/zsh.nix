{
  flake.modules.darwin.zsh.programs.zsh = {
    enable = true;

    # nix-darwin/home-manager handles completion init and the prompt
    enableGlobalCompInit = false;
    enableBashCompletion = false;
    promptInit = "";
  };

  flake.modules.homeManager.zsh =
    { config, ... }:
    {
      programs.zsh = {
        enable = true;
        enableCompletion = true;
        defaultKeymap = "emacs";
        autosuggestion.enable = true;
        fastSyntaxHighlighting.enable = true;

        history = {
          path = "${config.xdg.stateHome}/zsh/history";
          size = 100000;
          ignoreDups = false;
          ignoreAllDups = false;
          saveNoDups = false;
          findNoDups = true;
        };

        setOptions = [
          "HIST_VERIFY"
          "HIST_REDUCE_BLANKS"

          "COMPLETE_IN_WORD"
          "ALWAYS_TO_END"

          "INTERACTIVE_COMMENTS"

          "NO_FLOW_CONTROL"
        ];
      };
    };
}
