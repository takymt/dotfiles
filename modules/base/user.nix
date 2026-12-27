{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.dotfiles.user) username;
in
{
  options.dotfiles.user = {
    username = lib.mkOption {
      type = lib.types.str;
      description = "Login name on this Mac";
    };
    email = lib.mkOption {
      type = lib.types.str;
      description = "Public email address";
    };
  };

  config.dotfiles.user = {
    username = "takuto-yamamoto";
    email = "takuto.yamamoto.dev@gmail.com";
  };

  config.flake.modules.darwin.user = {
    imports = [ inputs.home-manager.darwinModules.default ];

    system.primaryUser = username;
    users.users.${username}.home = "/Users/${username}";

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${username}.home = {
        stateVersion = "27.05";
        language.base = "en_US.UTF-8";
      };
    };
  };
}
