# Parse the given Nushell scripts, or all of them. nufmt accepts broken ones.
const root = path self ..

def main [...files: path] {
    cd $root
    for file in (if ($files | is-empty) { glob **/*.nu } else { $files }) {
        print $file
        nu-check --debug ($file | path expand)
    }
}
