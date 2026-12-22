# vpn

Puts chosen services in a network namespace (wg) whose only way out is a WireGuard tunnel. If the tunnel goes down, those services lose the network. They never fall back to the home connection.
Built on [VPN-Confinement](https://github.com/Maroka-chan/VPN-Confinement).

## Turning it on


1. TODO : WireGuard config to `/var/lib/secrets/wg.conf`.
2. On the host: `my.vpn.enable = true;`
3. In each service that should go through the tunnel:

   ```nix
   systemd.services.<name>.my.vpn = {
     enable = true;
     ports = [ 8080 ];  # ports the host needs to reach
   };
   ```

Whithout the file, the namespace and the confined services are skipped, not failed.

## What you get

- Confined services leave the network with the VPN's IP.
- Tunnel stopped, server unreachable or tunnel restarting: nothing goes out through the home IP.
- IPv6 only through the tunnel, and only if `wg.conf` has a v6 address; never through the home connection.
- No new connections to the LAN.
- A compromised service cannot climb back to the host network. The build fails if a confined service runs as root, has **CAP_NET_ADMIN/CAP_SYS_ADMIN**, or drops RestrictNamespaces.

## Things to know

- **Reaching a confined app:** the host does it through the bridge (192.168.15.1), so Caddy and the exporters work. From the LAN, go through Caddy.
  A LAN packet sent straight to a mapped port does reach the app, but the reply leaves through the tunnel, so the connection never completes. Adding the LAN to my.vpn.allowedIngress would make it complete, without Caddy or TLS in front.
- **Services that talk to each other** must sit on the same side: both confined, or neither.
- **Changing `wg.conf`:** Run `sudo vpn-check reload`. (TODO: add watcher)

## DNS (optional)

By default the namespace uses the `DNS =` line of `wg.conf`, usually the provider's resolver.

## Checking

TODO
