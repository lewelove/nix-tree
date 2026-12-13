{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # The Cinnamon app set already brings Nemo, xed, pix, xreader, celluloid,
    # file-roller and gnome-calculator; LibreOffice is added after the first
    # boot, once /nix lives on the disk.
    firefox
    libreoffice

    fastfetch
    tmux

    # Rebuild tooling for a host we manage remotely.
    nh
    nix-output-monitor

    git
    lm_sensors
    pciutils
    usbutils
    powertop
  ];
}
