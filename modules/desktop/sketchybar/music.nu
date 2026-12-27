let info = $env.INFO? | default '{}' | from json
if ($info.Name? | is-empty) or $info."Player State"? == "Stopped" {
    ^sketchybar --set $env.NAME drawing=off
} else {
    let title = [$info.Name $info.Artist?] | compact --empty | str join ' - '
    ^sketchybar --set $env.NAME drawing=on $"label=($title)"
}
