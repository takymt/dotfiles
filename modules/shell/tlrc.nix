{
  flake.modules.homeManager.tlrc =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.tlrc ];
    };
}
