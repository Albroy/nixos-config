# images

Installer ISO for any host of this repo

## Build

```bash
nix-build images
```

Uses the nixpkgs pinned in unflake.nix

## Ventoy

```bash
cp result/iso/*.iso /run/media/$USER/Ventoy/
```


## Install

1. Boot the ISO from Ventoy.
2. Network: plug Ethernet, or

   ```bash
   nmcli device wifi connect <ssid> --ask
   ```

3. Find the target disk

   ```bash
   ls -l /dev/disk/by-id/
   ```

4. Install:

   ```bash
   n-install <host> [user] /dev/disk/by-id/<disk>
   ```

`n-install` **erases the whole disk** after asking you to retype its path.

The host must exist on the main branch or in the fb
