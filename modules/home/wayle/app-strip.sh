#!/usr/bin/env bash
# From https://github.com/throughere/.dotfiles
set -uo pipefail

action=$1
prefix=$XDG_RUNTIME_DIR/app-strip

if [[ $action == focus ]]; then
  address=$(tail -n1 "$prefix-$2" | jq -r '.address')
  exec hyprctl dispatch "hl.dsp.focus({ window = \"address:$address\" })"
fi

slots=$2
apps=$3
last=()
writes=()

# shellcheck disable=SC2016
render='
  .[0].id as $workspace
  | [.[1][] | select(.workspace.id == $workspace and .mapped and (.hidden | not))]
  | sort_by(.floating, .at[0], .at[1])
  | (map(.focusHistoryID) | index(min)) as $active
  | ([($active // 0) - $slots + 1, 0] | max) as $from
  | to_entries as $windows
  | range($from; $from + $slots) as $i
  | $windows[$i]
  | if . == null then 0 else
      .key as $position
      | .value
      | (.class | ascii_downcase) as $class
      | (if $class | startswith("steam_app_") then "steam_app" else $class end) as $key
      | {
          alt: (if $apps[0][$key] then $key else "default" end),
          text: (if $class == "" then "window" else $class end),
          tooltip: .title,
          class: (["app"] + if $position == $active then ["active"] else [] end),
          address: .address
        }
    end
'

publish() {
  local i=0 line
  while IFS= read -r line; do
    if [[ $line != "${last[i]:-}" ]]; then
      if ((${writes[i]:-0} % 500)); then
        printf '%s\n' "$line" >>"$prefix-$i"
      else
        printf '%s\n' "$line" >"$prefix-$i.new"
        mv "$prefix-$i.new" "$prefix-$i"
      fi
      writes[i]=$((${writes[i]:-0} + 1))
      last[i]=$line
    fi
    i=$((i + 1))
  done < <(hyprctl -j --batch "activeworkspace ; clients" | jq -cs --argjson slots "$slots" --slurpfile apps "$apps" "$render")
}

exec {events}< <(
  socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" |
    grep --line-buffered -E '^(workspace|focusedmon|activewindow|openwindow|closewindow|movewindow|changefloatingmode)>>'
)

publish
while :; do
  if IFS= read -r -t 1 -u "$events" _; then
    while IFS= read -r -t 0.02 -u "$events" _; do :; done
  elif (($? <= 128)); then
    exit 1
  fi
  publish
done
