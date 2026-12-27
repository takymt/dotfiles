{
  flake.modules.homeManager.whatsapp =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.whatsapp-for-mac ];
    };
}
