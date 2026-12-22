# vpn-check [--kill]: exit IP differs from the host's; --kill also proves the kill switch.
# vpn-check status: passive, no network request: netns, tunnel, firewall, confined processes.
# vpn-check reload: re-reads the wg .conf (outside the store: nix-switch never does), then status + exit check.
# Env: NS (netns), URL (returns the caller's IP), BRIDGE (host side of the veth),
#      SERVICES (confined units).

status() {
  [ "$(id -u)" = 0 ] || die "status needs root"
  local fail=0 ino peers key ts age s pid caps
  bad() { warn "$*"; fail=1; }

  ino=$(stat -Lc %i "/run/netns/$NS") || die "namespace $NS missing"
  ip -n "$NS" route show default | grep -q "dev ${NS}0" || bad "default route not via ${NS}0"
  ip netns exec "$NS" iptables -S OUTPUT \
    | grep -qx -- "-A OUTPUT -o veth-$NS -m conntrack --ctstate NEW -j DROP" \
    || bad "kill switch rule missing"

  peers=$(ip netns exec "$NS" wg show "${NS}0" latest-handshakes) || bad "${NS}0 unreadable"
  [ -n "$peers" ] || bad "no WireGuard peer"
  while read -r key ts; do
    [ -n "$key" ] || continue
    if [ "$ts" = 0 ]; then
      bad "peer ${key:0:8}: no handshake"
    else
      age=$(($(date +%s) - ts))
      info "peer ${key:0:8}: handshake ${age}s ago"
      # WireGuard rekeys every 2 min under traffic
      [ "$age" -lt 180 ] || warn "peer ${key:0:8}: stale handshake"
    fi
  done <<<"$peers"

  for s in $SERVICES; do
    pid=$(systemctl show -p MainPID --value "$s.service")
    if [ "$pid" = 0 ]; then
      info "$s: not running"
      continue
    fi
    [ "$(stat -Lc %i "/proc/$pid/ns/net")" = "$ino" ] || bad "$s: not in $NS"
    # inside its mount ns: /etc/resolv.conf is an absolute symlink, /proc/<pid>/root would follow the host's
    nsenter -t "$pid" -m -- cat /etc/resolv.conf | cmp -s - "/etc/netns/$NS/resolv.conf" \
      || bad "$s: resolv.conf differs from $NS"
    caps=$(awk '/^CapEff/ { print $2 }' "/proc/$pid/status")
    # CAP_NET_ADMIN (12), CAP_SYS_ADMIN (21)
    (((16#$caps & 0x201000) == 0)) || bad "$s: CAP_NET_ADMIN or CAP_SYS_ADMIN effective"
    info "$s: confined (pid $pid)"
  done

  [ "$fail" = 0 ] || die "status: problems found"
  ok "status: OK"
}

# -4 on both sides: v4 vs v6 exit IPs always differ
get() { curl -4 -fsS --max-time 10 "$URL"; }
confined() { vpntunnel "$NS" curl -4 -fsS --max-time 10 "$@" "$URL"; }

reload() {
  [ "$(id -u)" = 0 ] || die "reload needs root"
  # reload, not restart: a new namespace would strand the confined services
  run systemctl reload-or-restart "$NS.service"
  run systemctl restart "$NS-tunnel.service"
  # the tunnel unit is Type=simple and retries in the background
  local end=$((SECONDS + 30))
  until confined --max-time 3 >/dev/null 2>&1; do
    ((SECONDS < end)) || die "no exit through the tunnel 30s after reload: check the .conf, journalctl -u $NS-tunnel"
    sleep 1
  done
}

case "${1:-}" in
  status)
    status
    exit
    ;;
  reload)
    reload
    status
    ;;
  "" | --kill) ;;
  *) die "usage: vpn-check [--kill | status | reload]" ;;
esac

host=$(awk -F/ '{ print $3 }' <<<"$URL")
host=${host%%:*}

host_ip=$(get) || die "host cannot reach $URL"
vpn_ip=$(confined) || die "no exit through the tunnel"
info "host: $host_ip"
info "vpn:  $vpn_ip"
[ "$host_ip" != "$vpn_ip" ] || die "VPN exit IP equals host IP"

if [ "${1:-}" = --kill ]; then
  [ "$(id -u)" = 0 ] || die "--kill needs root"
  addr=$(getent ahostsv4 "$host" | awk '{ print $1; exit }')
  [ -n "$addr" ] || die "cannot resolve $host"
  # skip the netns DNS: it is down with the tunnel
  pin=(--resolve "$host:80:$addr" --resolve "$host:443:$addr")
  drops() {
    ip netns exec "$NS" iptables -nvx -L OUTPUT \
      | awk -v veth="veth-$NS" '$3 == "DROP" && $7 == veth && /ctstate NEW/ { print $1 }'
  }

  # restart the tunnel only if it was up: never undo a deliberate stop
  was_active=$(systemctl is-active "$NS-tunnel.service" || true)
  trap 'ip -n "$NS" route del "$addr/32" 2>/dev/null; [ "$was_active" != active ] || systemctl start "$NS-tunnel.service"' EXIT
  # peers removed: the tunnel drops everything
  run systemctl stop "$NS-tunnel.service"
  ! confined "${pin[@]}" 2>/dev/null || die "traffic leaves with no peer"
  # route the check host to the veth: only the netns firewall can stop it
  run ip -n "$NS" route add "$addr/32" via "$BRIDGE"
  before=$(drops)
  ! confined "${pin[@]}" 2>/dev/null || die "traffic leaves through the veth"
  [ "$(drops)" -gt "$before" ] || die "veth kill switch rule did not fire"
  ok "kill switch: blocked"
fi
ok OK
