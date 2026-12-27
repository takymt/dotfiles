{ config, inputs, ... }:
let
  overlay = final: _prev: {
    # Drop the local package once nixpkgs ships the Darwin app bundle.
    # https://github.com/NixOS/nixpkgs/pull/597185
    rex-terminal = final.callPackage ../../packages/rex-terminal/package.nix { };

    # nixComponents_git pulls in incompatible libgit2 2.x. Drop the stable input
    # when the lock includes upstream's switch to nixComponents_2_35.
    # https://github.com/NixOS/nixpkgs/issues/606560
    inherit (inputs.nixpkgs-stable.legacyPackages.${final.stdenv.hostPlatform.system}) devenv;
  };
  unfree = [
    "claude-code"
    "google-chrome"
    "rex-terminal"
    "vscode"
  ];
  nixpkgsConfig.allowUnfreePredicate = pkg: builtins.elem (inputs.nixpkgs.lib.getName pkg) unfree;
in
{
  flake.overlays.default = overlay;

  flake.modules.darwin.packages.nixpkgs = {
    overlays = [ config.flake.overlays.default ];
    config = nixpkgsConfig;
  };

  perSystem =
    { system, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ overlay ];
        config = nixpkgsConfig;
      };
    in
    {
      packages = { inherit (pkgs) rex-terminal; };
    };
}
