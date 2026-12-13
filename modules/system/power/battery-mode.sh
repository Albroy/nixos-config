# Pick the battery charge mode with rofi (Long_Life caps charge around 80%).
f=/sys/class/power_supply/BAT0/charge_types
current=$(grep -o '\[[^]]*\]' "$f" | tr -d '[]')

sel=$(tr ' ' '\n' <"$f" | tr -d '[]' \
  | sed "s/^$current\$/$current (current)/" \
  | rofi -dmenu -i -p "Battery mode" | awk '{print $1}')
[ -z "$sel" ] && exit 0

if echo "$sel" >"$f"; then
  notify-send "Battery" "Charge mode: $sel"
else
  notify-send -u critical "Battery" "Failed to set $sel"
fi
