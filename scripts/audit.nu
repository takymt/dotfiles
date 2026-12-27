# Start outside the project and discard the calling devenv environment.
def unmanaged-path [command: string] {
    cd $env.HOME
    let profile = $env.HOME | path join .nix-profile bin
    ^/usr/bin/env -i $"HOME=($env.HOME)" $"USER=($env.USER)" TERM=dumb /bin/zsh -lc $command
    | lines
    | uniq
    | sort
    | where {|dir|
        $dir != $profile and $dir !~ '^(/nix/|/run/current-system/|/etc/profiles/|/usr/bin$|/bin$|/usr/sbin$|/sbin$|/System/|/var/run/com\.apple\.)'
    }
}

def applications [] {
    glob /Applications/*.app
    | append (glob ~/Applications/*.app)
    | sort
    | each {|app|
        let contents = $app | path join Contents
        let id = (^defaults read ($contents | path join Info) CFBundleIdentifier | complete)
        if ($id.stdout | str starts-with "com.apple.") { return null }
        let framework = (^find $contents -maxdepth 6 -name 'Electron Framework.framework' -print -quit | complete)
        {name: ($app | path basename), electron: ($framework.stdout | is-not-empty)}
    }
}

export def main [] {
    {
        path: (unmanaged-path 'print -rl -- $path')
        nushell_path: (unmanaged-path "exec nu -i -c '$env.PATH | str join (char nl)'")
        apps: (applications)
        homebrew: {
            formulae: (glob /opt/homebrew/Cellar/* | length)
            casks: (glob /opt/homebrew/Caskroom/* | length)
        }
        profile: (^nix profile list --json | from json | get elements)
        local_bin: (glob ~/.local/bin/* | path basename | sort)
    }
}
