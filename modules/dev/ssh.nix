{
  flake.modules.homeManager.ssh.programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "~/.ssh/config.local" ];
    settings."*" = {
      AddKeysToAgent = "yes";
      IdentitiesOnly = "yes";
      IgnoreUnknown = "UseKeychain";
      UseKeychain = "yes";
    };
  };
}
