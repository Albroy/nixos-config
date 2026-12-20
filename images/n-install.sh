# n-install <host> [user] <disk>: WIPES <disk>, then installs <host> on it.
# [user] gets the password prompt at the end

[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
case $# in
  2) host=$1 user=alb disk=$2 ;;
  3) host=$1 user=$2 disk=$3 ;;
  *) die "usage: n-install <host> [user] <disk>   (disk: /dev/disk/by-id/...)" ;;
esac
arg=$disk
disk=$(readlink -f "$arg")
[ -b "$disk" ] || die "$arg is not a block device"
[ "$(lsblk -dno TYPE "$disk")" = disk ] || die "$arg is a partition, give the whole disk"

step "network"
if ! { nm-online -q -t 30 && curl -fsSI --max-time 10 https://cache.nixos.org >/dev/null; }; then
  die "no network. Plug Ethernet, or: nmcli device wifi connect <ssid> --ask"
fi

step "config"
src=$(mktemp -d)/nixos
if git clone -q "$REPO" "$src"; then
  echo "using $REPO ($(git -C "$src" rev-parse --short HEAD))"
else
  cp -r "$SNAPSHOT" "$src"
  chmod -R u+w "$src"
  warn "clone failed, using the ISO snapshot (may be outdated)"
fi
[ -d "$src/modules/hosts/$host" ] \
  || die "unknown host '$host'. Known: $(find "$src/modules/hosts" -mindepth 1 -maxdepth 1 -type d -printf '%f ')"

step "disk"
boot_disks=$(lsblk -nsro NAME,TYPE "$(findmnt -no SOURCE /iso)" | awk '$2 == "disk" { print $1 }')
for d in $boot_disks; do
  [ "/dev/$d" != "$disk" ] || die "$disk is the boot USB"
done
[ -z "$(lsblk -nro MOUNTPOINTS "$disk" | tr -d '[:space:]')" ] || die "$disk has mounted partitions"

lsblk -o NAME,MODEL,SIZE,TYPE,FSTYPE,LABEL "$disk"
echo
echo "${C_BOLD}${C_RED}EVERYTHING ON $disk WILL BE ERASED.${C_RESET}"
read -rp "Type $disk to confirm: " answer
[ "$answer" = "$disk" ] || die "aborted"

step "partition"
# Too lazy : fixed layout
wipefs -af "$disk"
parted -s "$disk" -- \
  mklabel gpt \
  mkpart ESP fat32 1MiB 1GiB \
  set 1 esp on \
  mkpart nixos ext4 1GiB 100%
udevadm settle
mapfile -t parts < <(lsblk -nlpo NAME,TYPE "$disk" | awk '$2 == "part" { print $1 }')
mkfs.fat -F 32 -n BOOT "${parts[0]}"
mkfs.ext4 -F -L nixos "${parts[1]}"
udevadm settle

trap 'umount -R /mnt 2>/dev/null || true' EXIT
mount "${parts[1]}" /mnt
mkdir -p /mnt/boot
mount -o umask=077 "${parts[0]}" /mnt/boot

config=/mnt/etc/nixos
mkdir -p /mnt/etc
cp -a "$src" "$config"
nixos-generate-config --root /mnt --show-hardware-config > "$config/hardware-configuration.nix"

# Wifi joined on the live ISO, kept for the first boot
nm=etc/NetworkManager/system-connections
shopt -s nullglob
wifi=("/$nm"/*.nmconnection)
shopt -u nullglob
if [ ${#wifi[@]} -gt 0 ]; then
  mkdir -p "/mnt/$nm"
  chmod 700 "/mnt/$nm"
  cp -p "${wifi[@]}" "/mnt/$nm/"
  echo "kept wifi: $(find "/mnt/$nm" -name '*.nmconnection' -printf '%f ')"
fi

step "install"
opts=(--option extra-experimental-features fetch-tree)
nixpkgs=$(nix-instantiate "${opts[@]}" --eval -E "(import $config/unflake.nix).nixpkgs.outPath" | tr -d '"')
NIXOS_HOST=$host nixos-install --root /mnt --no-channel-copy -I "nixpkgs=$nixpkgs" "${opts[@]}"

grafana=$(nix-instantiate "${opts[@]}" --eval -E "(import $config).nixosConfigurations.$host.config.services.grafana.enable")
if [ "$grafana" = true ]; then
  step "secrets"
  secrets=/mnt/var/lib/secrets
  install -d -m 700 "$secrets"
  (
    umask 077
    [ -e "$secrets/grafana-admin-password" ] || openssl rand -base64 24 >"$secrets/grafana-admin-password"
    [ -e "$secrets/grafana-secret-key" ] || openssl rand -hex 32 >"$secrets/grafana-secret-key"
  )
  echo "grafana admin password: /var/lib/secrets/grafana-admin-password"
fi

step "password for $user"
nixos-enter --root /mnt -c "id $user" >/dev/null 2>&1 \
  || die "no user '$user' in $host. Installed anyway: reboot, log in as root, then passwd <user>"
nixos-enter --root /mnt -c "passwd $user"

ok "Done. Remove the USB and reboot."
