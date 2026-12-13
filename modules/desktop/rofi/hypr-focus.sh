entries=$(hyprctl clients -j | jq -r '
  .[] | select(.mapped and (.hidden | not))
  | "\(.title)  [ws \(.workspace.id)] — \(.class)\t\(.address)"')

if [[ -z "$entries" ]]; then
  notify-send -t 1500 "Focus" "Aucune fenêtre ouverte"
  exit 0
fi

choice=$(printf '%s\n' "$entries" \
  | rofi -dmenu -i -p "Fenêtre" -display-columns 1 -display-column-separator $'\t') || exit 0

addr=$(printf '%s' "$choice" | cut -f2)
[[ -n "$addr" ]] || exit 0

hyprctl dispatch "hl.dsp.focus({ window = 'address:$addr' })" >/dev/null
