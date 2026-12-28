{ config, inputs, ... }:
let
  overlay = final: prev: {
    # macOS 27.3 requires 0.23.0-Beta. Drop once the lock includes it.
    # https://github.com/NixOS/nixpkgs/pull/601806
    aerospace =
      let
        version = "0.23.0-Beta";
      in
      if final.lib.versionAtLeast prev.aerospace.version version then
        prev.aerospace
      else
        prev.aerospace.overrideAttrs (
          finalAttrs: _: {
            inherit version;
            src = final.fetchzip {
              url = "https://github.com/nikitabobko/AeroSpace/releases/download/v${finalAttrs.version}/AeroSpace-v${finalAttrs.version}.zip";
              hash = "sha256-4qrUipy0/Macwv6Pz3ByNPpT2m/kpl2kCj+QzeBvA44=";
            };
          }
        );

    # Drop the local package once nixpkgs ships the Darwin app bundle.
    # https://github.com/NixOS/nixpkgs/pull/597185
    rex-terminal = final.callPackage ../../packages/rex-terminal/package.nix { };

    # Stripping invalidates Zoom's signature. Drop once nixpkgs skips it on Darwin.
    # https://github.com/NixOS/nixpkgs/blob/master/pkgs/by-name/zo/zoom-us/package.nix
    zoom-us = prev.zoom-us.overrideAttrs { dontStrip = true; };

    # Coding agents come from llm-agents.
    inherit (inputs.llm-agents.packages.${final.stdenv.hostPlatform.system})
      chatgpt
      claude-code
      claude-desktop
      codex
      grok
      grok-bot
      opencode
      ;

    # nixComponents_git pulls in incompatible libgit2 2.x. Drop the stable input
    # when the lock includes upstream's switch to nixComponents_2_35.
    # https://github.com/NixOS/nixpkgs/issues/606560
    inherit (inputs.nixpkgs-stable.legacyPackages.${final.stdenv.hostPlatform.system}) devenv;
  };
  unfree = [
    "google-chrome"
    "raycast"
    "rex-terminal"
    "vscode"
    "whatsapp-for-mac"
    "zoom"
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
