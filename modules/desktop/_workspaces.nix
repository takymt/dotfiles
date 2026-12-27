let
  definitions = {
    "1" = {
      icon = "f015";
      apps = [ ];
    };
    "2" = {
      icon = "f489";
      apps = [ "com.superlogical.rex" ];
    };
    "3" = {
      icon = "ee0d";
      apps = [
        "com.anthropic.claudefordesktop"
        "com.anysphere.sand" # Grok Bot
        "com.openai.codex"
      ];
    };
    "4" = {
      icon = "f268";
      apps = [ "com.google.Chrome" ];
    };
    "5" = {
      icon = "f086";
      apps = [
        "com.apple.MobileSMS"
        "jp.naver.line.mac"
        "net.whatsapp.WhatsApp"
        "us.zoom.xos"
      ];
    };
    "6" = {
      icon = "f001";
      apps = [ "com.apple.Music" ];
    };
    "7" = { };
    "8" = { };
    "9" = { };
  };
  ids = builtins.attrNames definitions;
in
{
  inherit ids definitions;
  persistent = builtins.filter (id: definitions.${id} ? icon) ids;
}
