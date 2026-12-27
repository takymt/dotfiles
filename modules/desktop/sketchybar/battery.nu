let status = (^/usr/bin/pmset -g batt)
let percent = $status | parse -r '(?<percent>\d+)%' | get -o 0.percent
if $percent == null {
    ^sketchybar --set $env.NAME drawing=off
    exit
}
let icon = if ($status | str contains 'AC Power') {
    "\u{f0e7}"
} else {
    match ($percent | into int) {
        80..100 => "\u{f240}"
        60..79 => "\u{f241}"
        40..59 => "\u{f242}"
        20..39 => "\u{f243}"
        _ => "\u{f244}"
    }
}
^sketchybar --set $env.NAME drawing=on $"icon=($icon)" $"label=($percent)%"
