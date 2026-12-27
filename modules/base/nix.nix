# Determinate Nix owns the Nix config and daemon; this turns off nix-darwin's own management.
{ inputs, ... }:
{
  flake.modules.darwin.nix = {
    imports = [ inputs.determinate.darwinModules.default ];
    determinateNix = {
      enable = true;

      # Prebuilt packages for llm-agents.nix
      customSettings = {
        extra-substituters = [ "https://cache.numtide.com" ];
        extra-trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };
    };

    # Allow nix-darwin to back up the installer's default config.
    environment.etc."nix/nix.custom.conf".knownSha256Hashes = [
      "3bd68ef979a42070a44f8d82c205cfd8e8cca425d91253ec2c10a88179bb34aa"
    ];
  };
}
