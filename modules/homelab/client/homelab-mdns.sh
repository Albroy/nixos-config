[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"

dev=$(ip -4 route show default | awk '{ print $5; exit }')

# grep finds nothing when mDNS is down
rules() { iptables -S nixos-fw | { grep -F -- "--comment $TAG" || true; }; }
is_up() { [ -n "$(rules)" ]; }

up() {
  [ -n "$dev" ] || die "no default route"
  run nmcli device modify "$dev" connection.mdns 1 >/dev/null
  run iptables -I nixos-fw -i "$dev" -p udp --dport 5353 -m comment --comment "$TAG" -j nixos-fw-accept
}

close() {
  rules | sed 's/^-A/-D/' | while read -r rule; do eval "run iptables $rule"; done
}

down() {
  close
  [ -z "$dev" ] || run nmcli device modify "$dev" connection.mdns 0 >/dev/null || true
}

state() { if is_up; then echo UP; else echo DOWN; fi; }

case "${1:-toggle}" in
  toggle)
    if is_up; then down; else up; fi
    state
    ;;
  status)
    state
    if is_up; then resolvectl query "$HOST" || true; fi
    ;;
  close-rules)
    close
    ;;
  *)
    die "usage: h-homelab-mdns [status]"
    ;;
esac
