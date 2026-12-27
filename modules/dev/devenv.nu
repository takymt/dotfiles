def has-project [] {
    mut dir = $env.PWD
    loop {
        if ($dir | path join devenv.nix | path exists) { return true }
        let parent = $dir | path dirname
        if $parent == $dir { return false }
        $dir = $parent
    }
}

# Wrap only the closure added by devenv. Leave unfamiliar registrations intact.
export def --env guard-devenv [previous: list<any>] {
    let added = $env.config.hooks.pre_prompt | skip ($previous | length)
    if ($added | length) != 1 or ($added.0 | describe) != 'closure' { return }
    let hook = $added.0
    $env.config.hooks.pre_prompt = ($previous | append {||
        if 'DEVENV_ROOT' in $env or (should-check-project) {
            do --env $hook
        }
    })
}

def --env should-check-project [] {

    # Keep trust checks live in projects and notice 'devenv init' without a cd.
    let was_project = ($env.DOTFILES_DEVENV_PROJECT? == 'yes')
    if $env.DOTFILES_DEVENV_PWD? != $env.PWD or (not $was_project and ('devenv.nix' | path exists)) {
        $env.DOTFILES_DEVENV_PWD = $env.PWD
        $env.DOTFILES_DEVENV_PROJECT = if (has-project) { 'yes' } else { 'no' }
    }

    # Run once on departure so devenv can clear its own activation state.
    $was_project or $env.DOTFILES_DEVENV_PROJECT == 'yes'
}
