# Mount a USB partition picked with rofi; LUKS volumes are unlocked first.
devices=$(lsblk -Jpo NAME,PATH,HOTPLUG,FSTYPE,MOUNTPOINT,LABEL,SIZE | jq -r '
  .blockdevices[] | select(.hotplug == true) | .. | objects
  | select(.fstype != null and .mountpoint == null)
  | select(.fstype != "crypto_LUKS" or (.children | not))
  | "\(.path)  \(.label // "no label")  \(.size)  \(.fstype)"')

if [ -z "$devices" ]; then
  notify-send "USB" "No USB partition to mount"
  exit 0
fi

sel=$(printf '%s\n' "$devices" | rofi -dmenu -i -p "Mount" | awk '{print $1}')
[ -z "$sel" ] && exit 0
dev=$sel

if [ "$(lsblk -ndo FSTYPE "$dev")" = crypto_LUKS ]; then
  pass=$(rofi -dmenu -password -p "Passphrase" </dev/null)
  [ -z "$pass" ] && exit 0
  if ! out=$(printf '%s' "$pass" | udisksctl unlock -b "$dev" --key-file /dev/stdin); then
    notify-send -u critical "USB" "Wrong passphrase for $dev"
    exit 1
  fi
  dev=$(printf '%s\n' "$out" | grep -o '/dev/dm-[0-9]*')
fi

if out=$(udisksctl mount -b "$dev"); then
  notify-send "USB" "$out"
else
  notify-send -u critical "USB" "Failed to mount $dev"
fi

pkill -RTMIN+8 waybar || true
