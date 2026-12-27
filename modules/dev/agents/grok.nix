{
  flake.modules.homeManager.grok =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.grok ];
    };
}
