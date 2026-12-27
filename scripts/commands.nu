use audit.nu

const root = path self ..

def main [] { help main }

def "main check" [] {
    cd $root
    ^devenv tasks run check
}

def "main update" [] {
    cd $root
    ^nix flake update
    ^devenv update
}

def "main audit" [--json] {
    let report = (audit)
    if $json { return ($report | to json) }

    print "## Login PATH entries from neither Nix nor macOS"
    print ($report.path | str join (char nl))
    print "## Non-Apple applications"
    print $report.apps
    print "## Homebrew"
    print $report.homebrew
    print "## Imperatively installed Nix packages"
    print $report.profile
    print "## ~/.local/bin"
    print ($report.local_bin | str join (char nl))
}

def "main diff" [] {
    cd $root
    ^nix build '.#darwinConfigurations.mac.system' --out-link result

    if ("/run/current-system" | path exists) {
        ^nix store diff-closures /run/current-system ./result
    } else {
        print "Nothing activated yet, so there is no generation to compare."
        print "Commands in the user environment:"
        let home = (
            ^nix eval --raw $".#darwinConfigurations.mac.config.home-manager.users.(^id -un).home.path"
        )
        print (
            ls -s ($home | path join bin)
            | get name
            | sort
            | str join (char nl)
        )
    }
}

def require-terminal [] {
    if not (is-terminal --stdin) {
        print -e "Run this in an interactive terminal."
        exit 1
    }
}

def confirm [prompt: string] {
    if (input $"($prompt) [y/N] ") not-in [y Y] { exit 1 }
}

def "main switch" [] {
    require-terminal
    cd $root
    main diff
    confirm "Activate?"
    ^sudo ./result/sw/bin/darwin-rebuild switch --flake '.#mac'
}

def "main rollback" [] {
    require-terminal
    if (glob "/nix/var/nix/profiles/system-*-link" | length) < 2 {
        print -e "No earlier generation. To undo the first activation, run nix-darwin's darwin-uninstaller."
        exit 1
    }
    confirm "Go back one generation?"
    ^sudo darwin-rebuild --rollback
}
