{
  flake.modules.darwin.sketchybar.system.defaults.NSGlobalDomain._HIHideMenuBar = true;

  flake.modules.homeManager.sketchybar =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      sketchybar = lib.getExe config.programs.sketchybar.finalPackage;
      glyph = code: builtins.fromJSON ''"\u${code}"'';

      workspaces = import ../_workspaces.nix;
      workspaceIds = builtins.attrNames workspaces;
      nu = lib.getExe config.programs.nushell.package;
      addWorkspace = id: ''
        sketchybar --add item workspace.${id} left \
          --set workspace.${id} icon="${glyph workspaces.${id}.icon}" label.drawing=off \
            icon.padding_right=8 drawing=${if workspaces.${id}.persistent then "on" else "off"} \
            click_script="aerospace workspace ${id}"
      '';

      # Keep the frequent focus callback free of Nushell startup overhead.
      updateWorkspaces = pkgs.writeShellScript "sketchybar-workspaces" ''
        declare -A focused
        while read -r id is_focused; do
          focused[$id]=$is_focused
        done < <(aerospace list-workspaces --all --format '%{workspace} %{workspace-is-focused}')
        [ ''${#focused[@]} -gt 0 ] || exit 0

        args=()
        for id in ${toString workspaceIds}; do
          [ -v "focused[$id]" ] && drawing=on || drawing=off
          [ "''${focused[$id]}" = true ] && color=0xff7aa2f7 || color=0xffc0caf5
          args+=(--set "workspace.$id" drawing=$drawing icon.color=$color)
        done
        sketchybar "''${args[@]}"
      '';
      updateClock = pkgs.writeShellScript "sketchybar-clock" ''
        sketchybar --set "$NAME" label="$(date '+%a %m/%d %-I:%M %p')"
      '';
    in
    {
      programs.sketchybar = {
        enable = true;
        extraPackages = [ config.programs.aerospace.package ];
        config = ''
          # The height matches the notch area, which macOS keeps free of windows.
          sketchybar --bar position=top height=38 color=0xff1a1b26 padding_left=8 padding_right=8 \
            --default icon.font="Hack Nerd Font:Bold:16.0" icon.color=0xffc0caf5 \
              icon.padding_left=8 icon.padding_right=6 \
              label.font="Hack Nerd Font:Bold:13.0" label.color=0xffc0caf5 label.padding_right=8 \
              background.height=24 \
            --add event aerospace_change \
            --add event music_change com.apple.Music.playerInfo

          ${lib.concatMapStrings addWorkspace workspaceIds}
          sketchybar --add item workspaces left \
            --subscribe workspaces aerospace_change \
            --set workspaces drawing=off updates=on script="${updateWorkspaces}"

          sketchybar --add item clock right \
            --set clock update_freq=10 script="${updateClock}" \
              background.color=0xff9ece6a icon.drawing=off label.color=0xff1a1b26 label.padding_left=8 \
            --add item battery right \
            --subscribe battery power_source_change system_woke \
            --set battery update_freq=120 script="${nu} --no-config-file ${./battery.nu}" \
              background.color=0xff7aa2f7 icon.color=0xff1a1b26 label.color=0xff1a1b26 \
            --add item music right \
            --subscribe music music_change \
            --set music icon="${glyph "f001"}" drawing=off padding_right=16 label.max_chars=40 script="${nu} --no-config-file ${./music.nu}"

          sketchybar --update
        '';
      };

      launchd.agents.sketchybar.restartTriggers = [
        config.xdg.configFile."sketchybar/sketchybarrc".source
      ];

      programs.aerospace.settings =
        let
          refresh = "exec-and-forget ${sketchybar} --trigger aerospace_change";
        in
        {
          after-startup-command = [ refresh ];
          on-focus-changed = [ refresh ];
        };
    };
}
