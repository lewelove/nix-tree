# blr

A single-user desktop host, managed remotely.

## Desktop

COSMIC 1.12, the System76 desktop written in Rust. LightDM auto-login starts
COSMIC at boot with no login screen. The desktop lives in
`features/desktops/cosmic/cosmic.nix`; this host only lists `cosmic` in its
module list.

The Cinnamon bundle (`features/desktops/cinnamon/cinnamon.nix`, with `xclip`
and `vibrantlinux`) stays in the tree. Change `cosmic` to `cinnamon` in
`blr.nix` to switch back.

The Cinnamon settings do not carry over. Set the Russian input source and
Alt+Shift in COSMIC Settings, and set the idle and lock options there too.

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
- Locale `en_US` + `ru_RU`, keyboard `us,ru` (Alt+Shift), timezone UTC+5.
- LibreOffice is installed; no printer/scanner.
- `dotfiles` must be cloned to `/home/lewelove/dotfiles` and this repo to
  `/home/lewelove/nix-tree`; `nrs`/`nrb` depend on both paths.
- This host has no sops age key yet, so the `secrets` module is not imported.
