{
  flake.modules.homeManager.language-servers =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.gopls
        pkgs.nixd
        pkgs.rust-analyzer
        pkgs.typescript-language-server
      ];
    };
}
