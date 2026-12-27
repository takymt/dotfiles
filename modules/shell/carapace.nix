{
  flake.modules.homeManager.carapace =
    { lib, ... }:
    {
      programs.carapace.enable = true;

      # Keep zsh's prefix filtering. Drop this when Carapace delegates filtering to Nu.
      # https://github.com/carapace-sh/carapace/blob/master/internal/shell/nushell/snippet.go
      programs.nushell.extraConfig = lib.mkAfter ''
        let carapace_completer = $env.config.completions.external.completer
        $env.config.completions.external.completer = {|place|
          let candidates = with-env { CARAPACE_UNFILTERED: "1" } { do $carapace_completer $place }
          if $candidates != null {
            { completions: $candidates, options: { filter: true } }
          }
        }
      '';
    };
}
