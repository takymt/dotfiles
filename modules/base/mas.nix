{
  flake.modules.darwin.mas.programs.mas = {
    enable = true;
    update = false; # Otherwise every switch updates all App Store apps.
  };
}
