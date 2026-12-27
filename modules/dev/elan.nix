{
  flake.modules.homeManager.elan =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.elan ];
    };
}
