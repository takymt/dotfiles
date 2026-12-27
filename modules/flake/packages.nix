{ config, inputs, ... }:
let
  overlay = final: _prev: {
    # https://github.com/NixOS/nixpkgs/pull/597185
    rex-terminal = final.callPackage ../../packages/rex-terminal/package.nix { };

    zeno-zsh = final.callPackage ../../packages/zeno-zsh/package.nix { };

    # devenv: https://github.com/NixOS/nixpkgs/issues/606560
    # nixd: https://github.com/NixOS/nixpkgs/pull/606829
    inherit (inputs.nixpkgs-stable.legacyPackages.${final.stdenv.hostPlatform.system}) devenv nixd;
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
      packages = { inherit (pkgs) rex-terminal zeno-zsh; };
    };
}
