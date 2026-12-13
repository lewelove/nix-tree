# blr

A single-user desktop host, managed remotely.

## Desktop

Linux Mint's Cinnamon (Cinnamon 6.8 / `muffin` 6.8, the Mint 27 era). Wayland
is the default session; `cinnamon` (X11) stays selectable in LightDM as a
fallback. The DE lives in `programs/cinnamon/cinnamon.nix`; this host only
decides that it wants it.

Cinnamon 6.8 needs a newer nixpkgs than the original pin (which had 6.6), so
`flake.lock` was bumped for it.

## Disk

The previous Windows installation was dropped. `disko.nix` wipes
`/dev/disk/by-id/ata-TOSHIBA_MQ01ABF050_X6PGPDVKT`:

```
ESP  1 GiB  vfat  /boot
root 100%   btrfs @ /, @home /home, @nix /nix   compress=zstd, noatime
```

No swap partition (zram only, no hibernation) and no LUKS.

## Accounts

One user, `lewelove`, with LightDM autologin. `initialPassword` is a throwaway;
run `passwd` after the first boot. Root login is SSH-key only.

## Open items

- WiFi credentials are set in the NetworkManager applet after the first boot.
- LibreOffice is added with `nrs` if the host needs office documents.
- Locale, keyboard layouts and timezone are still the repo defaults
  (`en_US`, `us`, `Europe/Moscow`).
- Printer/scanner: not configured.
- `dotfiles` must be cloned to `/home/lewelove/dotfiles` and this repo to
  `/home/lewelove/nix-tree`; `nrs`/`nrb` depend on both paths.
- This host has no sops age key yet, so the `secrets` module is not imported.
