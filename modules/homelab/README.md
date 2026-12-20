# homelab

## Secrets

`n-install` creates them on a fresh install of a host with Grafana.

```bash
sudo install -d -m 700 /var/lib/secrets
sudo sh -c 'umask 077; openssl rand -base64 24 > /var/lib/secrets/grafana-admin-password; openssl rand -hex 32 > /var/lib/secrets/grafana-secret-key'
```
