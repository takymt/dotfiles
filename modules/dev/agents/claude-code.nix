{ inputs, lib, ... }:
let
  base = import ./_base.nix;
  denyAccess =
    path:
    let
      prefix = lib.optionalString (lib.hasPrefix "/" path) "/";
      suffix = lib.optionalString (lib.hasSuffix "/" path) "**";
    in
    "Read(${prefix}${path}${suffix})";
in
{
  flake.modules.homeManager.claude-code.programs.claude-code = {
    enable = true;
    inherit (base) context;

    # Keep user settings declarative. Runtime state lives separately.
    mutableSettings = false;
    settings = {
      model = "opus";
      effortLevel = "medium";
      permissions = {
        defaultMode = "auto";
        deny = map denyAccess base.sensitivePaths;
      };
      autoMemoryEnabled = false;
      cleanupPeriodDays = 365 * 100;
      attribution = {
        commit = "";
        pr = "";
      };
    };

    lspServers = {
      gopls = {
        command = "gopls";
        extensionToLanguage.".go" = "go";
      };
      nixd = {
        command = "nixd";
        extensionToLanguage.".nix" = "nix";
      };
      nushell = {
        command = "nu";
        args = [
          "--no-config-file"
          "--lsp"
        ];
        extensionToLanguage.".nu" = "nushell";
      };
      rust-analyzer = {
        command = "rust-analyzer";
        extensionToLanguage.".rs" = "rust";
      };
      typescript = {
        command = "typescript-language-server";
        args = [ "--stdio" ];
        extensionToLanguage = {
          ".cjs" = "javascript";
          ".cts" = "typescript";
          ".js" = "javascript";
          ".jsx" = "javascriptreact";
          ".mjs" = "javascript";
          ".mts" = "typescript";
          ".ts" = "typescript";
          ".tsx" = "typescriptreact";
        };
      };
    };

    plugins = {
      pstack = "${inputs.cursor-plugins}/harness/pstack/claude-code";
    };
  };
}
