{
  flake.modules.homeManager.deno =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.deno ];
    };
}
