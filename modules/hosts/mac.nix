{ config, inputs, ... }:
let
  inherit (config.dotfiles.user) username;
  inherit (config.flake.modules) darwin homeManager;
in
{
  flake.darwinConfigurations.mac = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      darwin.macos
      darwin.nix
      darwin.packages
      darwin.rex
      darwin.sketchybar
      darwin.user
      darwin.zsh
      {
        nixpkgs.hostPlatform = "aarch64-darwin";
        system.stateVersion = 7;
        home-manager.users.${username}.imports = [
          homeManager.aerospace
          homeManager.carapace
          homeManager.claude-code
          homeManager.codex
          homeManager.deno
          homeManager.devenv
          homeManager.elan
          homeManager.fd
          homeManager.fzf
          homeManager.ghq
          homeManager.git
          homeManager.google-chrome
          homeManager.hyperfine
          homeManager.language-servers
          homeManager.lazygit
          homeManager.macos
          homeManager.neovim
          homeManager.nushell
          homeManager.opencode
          homeManager.rex
          homeManager.ripgrep
          homeManager.sketchybar
          homeManager.ssh
          homeManager.starship
          homeManager.tlrc
          homeManager.vscode
          homeManager.xdg
          homeManager.yazi
          homeManager.zoxide
          homeManager.zsh
        ];
      }
    ];
  };
}
