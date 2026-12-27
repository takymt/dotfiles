# Git commit-msg hook: check the message against Conventional Commits.
# https://www.conventionalcommits.org/en/v1.0.0/

const types = [
    build
    chore
    ci
    docs
    feat
    fix
    perf
    refactor
    revert
    style
    test
]

def main [file: path] {
    let message = (
        open --raw $file
        | lines
        | take until {|line| $line =~ '^# -+ >8 -+$' } # commit.verbose appends the diff
        | where $it !~ '^#'
        | skip while {|line| $line | str trim | is-empty }
    )

    # Git rejects empty messages and writes the other ones itself.
    if ($message | is-empty) or $message.0 =~ '^(Merge |Revert "|(fixup|squash|amend)! )' { return }

    let pattern = '^(' + ($types | str join '|') + ')(\([^()]+\))?!?: \S'
    if $message.0 !~ $pattern {
        print -e $"Not a Conventional Commit: ($message.0)"
        print -e "Expected: <type>[(scope)][!]: <description>"
        print -e $"Types: ($types | str join ', ')"
        exit 1
    }

    if ($message | get -o 1 | default "" | str trim | is-not-empty) {
        print -e "Put a blank line between the header and the body."
        exit 1
    }
}
