{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # LibreOffice is added after the first boot, once /nix lives on the disk.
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
