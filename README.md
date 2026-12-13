# nixos

NixOS + Home Manager configuration, without flakes.

## Installation

```bash
sudo git cone git@github.com:Albroy/nixos-config.git /etc/nixos
```

First switch on a fresh machine (no `fetch-tree` in nix.conf, no pinned `NIX_PATH`):

```bash
P=$(nix-instantiate --option extra-experimental-features fetch-tree --eval -E '(import /etc/nixos/unflake.nix).nixpkgs.outPath' | tr -d '"')
sudo env NIX_PATH="nixpkgs=$P:nixos-config=/etc/nixos/configuration.nix" nixos-rebuild switch --option extra-experimental-features fetch-tree
```

## Usage

```bash
nix-switch   # alias: sudo nixos-rebuild switch --option extra-experimental-features fetch-tree
```

## Layout

```
configuration.nix   shim for nixos-rebuild
default.nix         evalModules(import-tree ./modules)
unflake.nix         GENERATED: pinned inputs
modules/
  meta/             options, my.user, inputs, overlays, home-manager wiring
  hosts/<host>/     host: aspects, hardware, monitors
  users/            user accounts
  system/           boot, locale, network, keyboard, nix
  desktop/          theme, hyprland, waybar, rofi, kitty, lock, screenshot, ocr
  shell/            bash, tmux, fzf, CLI tools
  dev/              git, neovim, lazygit, claude
  apps/             firefox, media, chat, passwords, gaming
```

## TODO

- nix-update-inputs [input]
- backup-home: choose the restic target type
- Host template

  ```bash
  sudo nixos-generate-config --show-hardware-config \
    > /etc/nixos/modules/hosts/<host>/_hardware-configuration.nix
  ```

## How it works

Uses the [dendritic pattern](https://github.com/mightyiam/dendritic):

- Every `.nix` file under `modules/` is a top-level module, loaded automatically by
  [import-tree](https://github.com/vic/import-tree). No import lists.
- One file (or folder) = one feature. It can set both NixOS and Home Manager config:
  `modules.nixos.<aspect>` and `modules.homeManager.<aspect>`.
- Each `modules.homeManager.X` is wired into `modules.nixos.X` automatically
  (`meta/home-manager.nix`). A host only composes NixOS aspects.
- Features declare `my.*` options; the host sets hardware-specific values.
- Files prefixed with `_` are ignored by import-tree.
