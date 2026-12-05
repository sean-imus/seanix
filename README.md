# seanix

NixOS and home-manager configuration for one laptop (`notebook`) and one user (`sean`).

## Layout

Every module is one feature and holds everything that feature needs: packages,
settings, colours, keybindings and window rules. Each file starts with a comment
saying what it does.

- `flake.nix` — inputs and the `notebook` system
- `modules/notebook.nix` — the host: identity, hardware, and the list of system modules
- `modules/sean.nix` — the user account and the list of home modules
- `modules/nixos/` — features that need system-level settings; their per-user
  parts sit in the same file under `home-manager.sharedModules`
- `modules/home/` — features that only need home-manager
- `modules/lib/` — plain functions, imported explicitly where used
- `secrets/` — sops-encrypted secrets
- `assets/` — wallpaper
- `install/` — installer scripts and the Ventoy theme, copied onto the install USB stick

## Installation

The install USB stick is a Ventoy stick that holds:

- on the Ventoy data partition: a NixOS live ISO and `install/usb-unlock.sh`
- on an extra LUKS-encrypted partition: `install/usb-install.sh` and the sops age key at `Privat/age-key.txt`

Boot the live ISO, connect to the internet (the installer clones this repo from
GitHub) and run:

```bash
sudo mount --mkdir /dev/mapper/VentoyPart /usb && sh /usb/usb-unlock.sh
```

It asks for the stick's LUKS password, then **erases the internal disk** set in
`modules/nixos/disk.nix`, installs NixOS and offers to reboot.
