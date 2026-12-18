# Unmount a USB partition picked with rofi, lock LUKS, power off the drive.
devices=$(lsblk -Jpo NAME,PATH,HOTPLUG,MOUNTPOINT,LABEL,SIZE | jq -r '
  .blockdevices[] | select(.hotplug == true) | .. | objects
  | select(.mountpoint != null)
  | "\(.path)  \(.label // "no label")  \(.size)  \(.mountpoint)"')

if [ -z "$devices" ]; then
  notify-send "USB" "No mounted USB drive"
  exit 0
fi

sel=$(printf '%s\n' "$devices" | rofi -dmenu -i -p "Eject" | awk '{print $1}')
[ -z "$sel" ] && exit 0

mnt=$(lsblk -no MOUNTPOINT "$sel")
notify-send "USB" "Writing pending data to $sel"
sync -f "$mnt"

if ! udisksctl unmount -b "$sel"; then
  notify-send -u critical "USB" "Failed to unmount $sel (busy?)"
  exit 1
fi

# Walk up to the whole disk
dev=$sel
while parent=$(lsblk -ndo PKNAME "$dev") && [ -n "$parent" ]; do
  dev="/dev/$parent"
  if [ "$(lsblk -ndo FSTYPE "$dev")" = crypto_LUKS ]; then
    udisksctl lock -b "$dev"
  fi
done

if lsblk -no MOUNTPOINT "$dev" | grep -q .; then
  notify-send "USB" "$sel unmounted ($dev still has mounted partitions)"
else
  udisksctl power-off -b "$dev" || true
  notify-send "USB" "$dev ejected, safe to remove"
fi

pkill -RTMIN+8 waybar || true
