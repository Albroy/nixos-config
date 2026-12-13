# Pick a power profile with rofi.
current=$(powerprofilesctl get)
sel=$(powerprofilesctl list | awk -F'[ *:]+' '/:$/{print $2}' \
  | sed "s/^$current\$/$current (current)/" \
  | rofi -dmenu -i -p "Power profile" | awk '{print $1}')
[ -z "$sel" ] && exit 0

if powerprofilesctl set "$sel"; then
  notify-send "Power" "Profile: $sel"
else
  notify-send -u critical "Power" "Failed to set $sel"
fi
