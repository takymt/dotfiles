use audit.nu

const root = path self ..

def main [] { help main }

def "main check" [] {
    cd $root
    ^devenv tasks run check
}

def "main update" [...inputs: string] {
    cd $root
    ^nix flake update ...$inputs
    if ($inputs | is-empty) { ^devenv update }
}

def "main audit" [--json] {
    let report = (audit)
    if $json { return ($report | to json) }

    print "## Login PATH entries from neither Nix nor macOS"
    print ($report.path | str join (char nl))
    print "## Nushell PATH entries from neither Nix nor macOS"
    print ($report.nushell_path | str join (char nl))
    print "## Non-Apple applications"
    print $report.apps
    print "## Homebrew"
    print $report.homebrew
    print "## Imperatively installed Nix packages"
    print $report.profile
    print "## ~/.local/bin"
    print ($report.local_bin | str join (char nl))
}

# Matches are by name and version, so expect false ones.
def "main vulns" [] {
    print -e "Scanning the active system. The first run downloads the NVD data."
    let scan = (^vulnix --closure --json /run/current-system | complete)

    # vulnix exits with 2 for findings and for its own errors alike.
    if ($scan.stdout | is-empty) {
        print -e $scan.stderr
        exit 1
    }

    $scan.stdout
    | from json
    | each {|package|
        let patched = (patched-cves $package.derivation)
        $package.affected_by
        | where $it not-in $patched
        | each {|cve|
            {
                score: ($package.cvssv3_basescore | get -o $cve)
                package: $package.name
                cve: $cve
                description: ($package.description | get -o $cve | default "" | str substring --grapheme-clusters 0..<80)
            }
        }
    }
    | flatten
    | sort-by {|row| $row.score | default (-1) } --reverse
}

# vulnix 1.12.5 misses patches set through __structuredAttrs.
# Drop this once https://github.com/nix-community/vulnix/pull/185 is released.
def patched-cves [derivation: path] {
    open --raw $derivation
    # The .drv embeds structured attributes as a quoted JSON string.
    | parse --regex '\("__json",(?<attrs>"(?:[^"\\]|\\.)*")\)'
    | get attrs
    | each {|attrs| $attrs | from json | from json | get -o patches | default [] }
    | flatten
    | parse --regex '(?i)(?<cve>CVE-\d{4}-\d+)'
    | get cve
    | str uppercase
}

def build-system [] {
    cd $root
    ^nix build '.#darwinConfigurations.mac.system' --out-link result --print-out-paths | lines | first
}

def "main diff" [] {
    show-diff (build-system)
}

def show-diff [system: path] {
    cd $root

    if ("/run/current-system" | path exists) {
        ^nix store diff-closures /run/current-system $system
    } else {
        print "Nothing activated yet, so there is no generation to compare."
        print "Commands in the user environment:"
        let bin = $system | path join etc profiles per-user (^id -un) bin
        print (
            ls -s $bin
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
    let system = (build-system)
    show-diff $system
    confirm "Activate?"
    # Mirror darwin-rebuild switch using the exact output reviewed above.
    ^sudo -H /nix/var/nix/profiles/default/bin/nix-env -p /nix/var/nix/profiles/system --set $system
    ^sudo -H ($system | path join sw bin darwin-rebuild) activate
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
