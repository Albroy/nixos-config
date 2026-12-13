# Back up $HOME with restic to a mounted USB drive (repo: <drive>/restic/<host>).
mounts=$(lsblk -Jpo NAME,PATH,HOTPLUG,MOUNTPOINT,LABEL | jq -r '
  .blockdevices[] | select(.hotplug == true) | .. | objects
  | select(.mountpoint != null) | "\(.mountpoint)\t\(.label // .path)"')

if [ -z "$mounts" ]; then
  notify-send "Backup" "No mounted USB drive (run usb-mount first)"
  exit 0
fi

target=$(printf '%s\n' "$mounts" | rofi -dmenu -i -p "Back up to" | cut -f1)
[ -z "$target" ] && exit 0

RESTIC_REPOSITORY="$target/restic/$(uname -n)"
export RESTIC_REPOSITORY
RESTIC_PASSWORD=$(rofi -dmenu -password -p "Repository password" </dev/null)
[ -z "$RESTIC_PASSWORD" ] && exit 0
export RESTIC_PASSWORD

if ! restic cat config >/dev/null 2>&1; then
  if [ -e "$RESTIC_REPOSITORY" ]; then
    notify-send -u critical "Backup" "Wrong password for $RESTIC_REPOSITORY"
    exit 1
  fi
  confirm=$(rofi -dmenu -password -p "New repository, confirm password" </dev/null)
  if [ "$confirm" != "$RESTIC_PASSWORD" ]; then
    notify-send -u critical "Backup" "Passwords do not match"
    exit 1
  fi
  restic init
fi

notify-send "Backup" "Started: $HOME to $RESTIC_REPOSITORY"

if summary=$(restic backup "$HOME" --json --exclude-caches \
  --exclude "$HOME/.cache" \
  --exclude "$HOME/Downloads" \
  --exclude "$HOME/.local/share/Trash" \
  --exclude "$HOME/.local/share/Steam" | tail -n 1); then
  added=$(jq -r '.data_added' <<<"$summary" | numfmt --to=iec)
  duration=$(jq -r '.total_duration | floor' <<<"$summary")
  notify-send "Backup" "Done: ${added}B added in ${duration}s"
else
  notify-send -u critical "Backup" "Failed, see: restic -r $RESTIC_REPOSITORY check"
  exit 1
fi
