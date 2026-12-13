sel=$(printf '%s\n' "Auto (schedule)" "Warm (4000K)" "Off" \
  | rofi -dmenu -i -p "Night light" | awk '{print $1}')

case "$sel" in
  Auto) systemctl --user restart hyprsunset ;;
  Warm) hyprctl hyprsunset temperature 4000 ;;
  Off) hyprctl hyprsunset identity ;;
  *) exit 0 ;;
esac

notify-send "Night light" "$sel"
