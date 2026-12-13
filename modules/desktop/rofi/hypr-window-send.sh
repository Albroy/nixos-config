counts=$(hyprctl workspaces -j | jq -r '.[] | "\(.id):\(.windows)"')

menu=""
for n in 1 2 3 4 5 6 7 8 9 10; do
  c=$(printf '%s\n' "$counts" | awk -F: -v n="$n" '$1==n{print $2}')
  menu+="$n   ($([ -n "$c" ] && echo "$c" || echo 0) win)\n"
done
menu+="empty   (next free)"

sel=$(printf '%b\n' "$menu" | rofi -dmenu -i -p "Send window to" | awk '{print $1}')
[ -z "$sel" ] && exit 0

hyprctl dispatch "hl.dsp.window.move({ workspace = '$sel' })"
