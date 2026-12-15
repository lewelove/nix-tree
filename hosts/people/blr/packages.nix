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

    # Clipboard access for scripts, the X11 counterpart of wl-clipboard.
    # Cinnamon already copies and pastes between apps without it.
    xclip

    # Display saturation for the AMD panel. The tool writes the color matrix
    # of the X11 output, so it works in the X11 session only. A Wayland
    # compositor keeps that matrix to itself.
    vibrantlinux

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
