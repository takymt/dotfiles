{
  flake.modules.homeManager.grok-bot =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      settings = {
        version = 1;
        autoUpdateWhenIdle = false;
        localToolPermission = "never";
        autoReviewInstructions.isEnabled = true;
      };
    in
    {
      home.packages = [ pkgs.grok-bot ];

      # Grok Bot also writes to settings.json.
      home.activation.grokBotSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] (
        lib.hm.generators.mkImpureConfigMerger {
          inherit pkgs;
          format = "json";
          empty = "{}";
          jqOperation = "$dynamic * $static";
          path = "${config.home.homeDirectory}/Library/Application Support/Grok Bot/settings.json";
          staticSettings = (pkgs.formats.json { }).generate "grok-bot-settings.json" settings;
          mode = "600";
        }
      );
    };
}
