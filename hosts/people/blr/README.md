# blr

Grandma's laptop, managed remotely: HP 255 G5, AMD A6-7310, Radeon R4,
6.7 GiB usable RAM, 500 GB HDD, Intel 3165 WiFi, 1366x768.

## Desktop

Linux Mint's Cinnamon, from the Mint 27 era (Cinnamon 6.8, `muffin` 6.8):
Wayland is fully supported there, so the default session is
`cinnamon-wayland`. `cinnamon` (X11) stays selectable in LightDM as the
fallback during the first weeks. The DE is configured in
`programs/cinnamon/cinnamon.nix`; the host only decides that it wants it.

Wayland Cinnamon needs nixpkgs unstable newer than the original pin
(Cinnamon 6.6 there); `flake.lock` was bumped for it.

## Disk

The previous Windows 10 install was dropped. `disko.nix` wipes
`/dev/disk/by-id/ata-TOSHIBA_MQ01ABF050_X6PGPDVKT`:

```
ESP  1 GiB  vfat  /boot
root 100%   btrfs @ /, @home /home, @nix /nix   compress=zstd, noatime
```

No swap partition (zram only, no hibernation) and no LUKS: the laptop never
leaves the house and must boot to the desktop without a passphrase.

## Accounts

One user, `lewelove`, autologin through LightDM. `initialPassword` is a
throwaway; run `passwd` before handing the machine over. root login is only
over SSH keys.

## Handover steps still open

- Configure her WiFi in the NetworkManager applet (the install only knows the
  wired network).
- Add LibreOffice after the first boot (`nrs`) if she needs documents.
- Locale, keyboard layouts and timezone are still repo defaults
  (`en_US`, `us`, `Europe/Moscow`); fix once known.
- Printer/scanner: not configured.
- `dotfiles` is cloned to `/home/lewelove/dotfiles` (public repo) and
  `nix-tree` to `/home/lewelove/nix-tree`; `nrs`/`nrb` depend on both paths.
- Sops: this host has no age key yet, so the `secrets` module is not imported.
