{ config, inputs, ... }:
let
  inherit (config.dotfiles.user) username;
  inherit (config.flake.modules) darwin homeManager;
in
{
  flake.darwinConfigurations.mac = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      darwin.line
      darwin.macos
      darwin.mas
      darwin.nix
      darwin.packages
      darwin.raycast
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
          homeManager.chatgpt
          homeManager.claude-code
          homeManager.claude-desktop
          homeManager.codex
          homeManager.default-browser
          homeManager.deno
          homeManager.devenv
          homeManager.elan
          homeManager.fd
          homeManager.fzf
          homeManager.ghq
          homeManager.git
          homeManager.google-chrome
          homeManager.grok
          homeManager.grok-bot
          homeManager.hyperfine
          homeManager.language-servers
          homeManager.lazygit
          homeManager.line
          homeManager.macos
          homeManager.neovim
          homeManager.nushell
          homeManager.opencode
          homeManager.raycast
          homeManager.rex
          homeManager.ripgrep
          homeManager.sketchybar
          homeManager.ssh
          homeManager.starship
          homeManager.tlrc
          homeManager.vscode
          homeManager.whatsapp
          homeManager.xdg
          homeManager.yazi
          homeManager.zoom
          homeManager.zoxide
          homeManager.zsh
        ];
      }
    ];
  };
}
