const repo = path self ..

const probe = r#'
set timeout 5
set stty_init "rows 30 columns 120"
log_user 0
set argv [split [read stdin] "\0"]
proc ready {marker} {
    expect {
        -exact "\033\[6n" { send -- "\033\[1;1R"; exp_continue }
        -exact $marker { return [clock microseconds] }
        -re {Error:|nu::} { puts stderr $expect_out(buffer); exit 1 }
        timeout { puts stderr $expect_out(buffer); exit 1 }
        eof { puts stderr $expect_out(buffer); exit 1 }
    }
}
set start [clock microseconds]
spawn -noecho {*}$argv
set first [ready "__READY1__"]
set enter [clock microseconds]
send -- "\r"
set next [ready "__READY2__"]
send -- "\004"
expect {
    -exact "\033\[6n" { send -- "\033\[1;1R"; exp_continue }
    timeout { exit 1 }
    eof {}
}
wait
puts "[expr {$first - $start}] [expr {$next - $enter}]"
exit 0
'#

# A distinct marker excludes cursor repaints of the first prompt.
const mark = r#'
if (which cdrepo | is-empty) or $env.STARSHIP_SHELL? != "nu" { error make {msg: "missing startup config"} }
$env.BENCH_N = 0
$env.config.hooks.pre_prompt ++= [{||
    $env.BENCH_N += 1
    $env.PROMPT_INDICATOR = $"__READY($env.BENCH_N)__"
}]
'#

def measure [case: record] {
    cd $case.cwd
    let args = $case.args
    if $case.pty {
        let times = $args | str join (char nul) | ^/usr/bin/expect -c $probe | str trim | split row ' ' | into int
        return {
            first: ($times.0 / 1000)
            redraw: ($times.1 / 1000)
        }
    }
    let elapsed = timeit {
        let result = run-external ...$args | complete
        if $result.exit_code != 0 {
            error make {msg: $"($case.name) failed: ($result.stderr)"}
        }
    }
    {
        elapsed: (($elapsed | into int) / 1000000)
    }
}

def startup-cases [root: path, suite: string] {
    let empty = $root | path join empty
    mkdir $empty
    let exe = $nu.current-exe | path expand
    let starship = which starship | first | get path | path expand
    let original = open --raw $nu.config-path
    let lines = $original | lines
    let init = $lines | where {|s| $s =~ 'starship init nu \| save' or $s =~ '^mkdir .*vendor/autoload' }
    if ($init | length) not-in [0 2] { error make {msg: 'Unexpected Starship configuration'} }
    let cached = $lines | where {|s| $s not-in $init } | str join (char nl)
    let before = if ($init | is-empty) {
        $cached + (char nl) + 'mkdir ($nu.data-dir | path join "vendor/autoload")' + (char nl) + $starship + ' init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")'
    } else { $original }
    let generated = with-env {PATH: [($starship | path dirname)]} { ^$starship init nu }
    let project = $root | path join git
    if $suite == prompt {
        ^git init --quiet $project
        'sample' | save ($project | path join untracked)
    }
    mut cases = []
    for mode in [original p1] {
        let home = $root | path join $mode
        let dir = $home | path join nushell vendor autoload
        mkdir $dir
        $generated | save ($dir | path join starship.nu)
        cp $nu.env-path ($home | path join env.nu)
        # A login shell can reset XDG_DATA_HOME. Never write to the installed autoload file.
        let config = if $mode == original { $before } else { $cached }
        let guard = 'if $nu.data-dir != $env.BENCH_DATA_DIR { error make {msg: "unexpected autoload directory"} }'
        ($guard + (char nl) + $config) | save ($home | path join config.nu)
        let base = [$exe --config-home $home]
        let repl = $base | append [-e $mark]
        let wrapper = [/bin/zsh -lc 'exec "$@"' bench] | append $repl
        let rows = if $suite == command {
            [
                {
                    name: login
                    pty: false
                    args: (
                        $base
                        | append [
                            -lc
                            'if (which cdrepo | is-empty) { error make {msg: "missing config"} }'
                        ]
                    )
                    cwd: $empty
                }
            ]
        } else if $suite == prompt {
            [
                {
                    name: git
                    pty: true
                    args: $repl
                    cwd: $project
                }
            ]
        } else {
            [
                {
                    name: direct
                    pty: true
                    args: $repl
                    cwd: $empty
                }
                {
                    name: wrapper
                    pty: true
                    args: $wrapper
                    cwd: $empty
                }
            ]
        }
        for row in $rows {
            $cases = $cases | append ($row | merge {mode: $mode, home: $home})
        }
    }
    if $suite == command {
        return ($cases | append [
            {name: nu, mode: control, pty: false, args: [$exe -c exit], cwd: $empty}
            {name: zsh, mode: control, pty: false, args: [/bin/zsh -c exit], cwd: $empty}
        ])
    }
    $cases
}

def devenv-cases [root: path] {
    [
        {
            name: project
            cwd: $repo
            args: [devenv hook-should-activate]
        }
        {
            name: outside
            cwd: $root
            args: [devenv hook-should-activate]
        }
        {
            name: version
            cwd: $repo
            args: [devenv --version]
        }
    ] | each {|row| $row | merge {mode: control, pty: false} }
}

def compare [cases: list<record>, runs: int] {
    1..($runs + 3) | each {|i|
        $cases | shuffle | enumerate | each {|entry|
            let case = $entry.item
            let times = if $case.mode == control { measure $case } else {
                let isolated = {
                    XDG_DATA_HOME: $case.home
                    BENCH_DATA_DIR: ($case.home | path join nushell | path expand)
                    STARSHIP_CONFIG: ($case.home | path join stock.toml)
                    TERM: xterm-256color
                }
                with-env $isolated { measure $case }
            }
            $times | transpose metric ms | each {|t|
                {round: ($i - 3), order: $entry.index, name: $case.name, mode: $case.mode} | merge $t
            }
        } | flatten
    } | skip 3 | flatten
}

# Keep the first call separate. Never persist the generated environment.
def environment [runs: int, entry: bool] {
    let args = if $entry {
        [devenv --offline shell true]
    } else {
        [devenv --offline print-dev-env --json]
    }
    let name = if $entry { 'shell' } else { 'evaluate' }
    let case = {
        name: $name
        args: $args
        cwd: $repo
        pty: false
    }
    0..$runs | each {|i|
        let time = measure $case
        let mode = if $i == 0 { 'first' } else { 'repeat' }
        {round: $i, order: 0, name: $name, mode: $mode, metric: elapsed, ms: $time.elapsed}
    }
}

def report [samples: list<record>, suite: string] {
    let summary = $samples | group-by name metric mode --to-table | each {|g|
        let v = $g.items.ms | sort
        let index = (($v | length) * 0.95 | math ceil) - 1
        {case: $g.name, metric: $g.metric, mode: $g.mode, n: ($v | length), p50_ms: ($v | math median | math round -p 2), p95_ms: ($v | get $index | math round -p 2)}
    } | sort-by case metric mode
    let dir = $repo | path join .local benchmarks
    mkdir $dir
    let now = date now
    let file = $dir | path join $"($suite)-($now | format date '%Y%m%d-%H%M%S-%f').json"
    let rev = ^git -C $repo rev-parse HEAD | str trim
    {
        suite: $suite
        date: $now
        head: $rev
        nu: (version).version
        starship: (^starship --version | lines | first)
        devenv: (^devenv --version | str trim)
        summary: $summary
        samples: $samples
    } | to json | save $file
    print $summary
    print $file
}

def main [
    suite: string = startup # startup, prompt, command, devenv, environment or entry
    --runs: int = 100 # Repetitions per case, excluding warmups or the first environment call.
] {
    if $runs < 1 { error make {msg: 'Expected at least one run'} }
    if $suite == entry and ('DEVENV_ROOT' in $env) {
        error make {msg: 'Measure shell entry from outside devenv'}
    }
    hide-env -i DEVENV_ROOT _DEVENV_HOOK_DIR STARSHIP_SHELL
    if $suite in [environment entry] {
        report (environment $runs ($suite == entry)) $suite
        return
    }
    let root = mktemp -d
    try {
        let cases = match $suite {
            'startup' | 'prompt' | 'command' => (startup-cases $root $suite)
            'devenv' => (devenv-cases $root)
            _ => { error make {msg: 'Unknown suite'} }
        }
        report (compare $cases $runs) $suite
    } catch {|err|
        try { rm -rfp $root } catch { print -e $"Temporary files retained in ($root)" }
        error make $err.raw
    }
    try { rm -rfp $root } catch { print -e $"Temporary files retained in ($root)" }
}
