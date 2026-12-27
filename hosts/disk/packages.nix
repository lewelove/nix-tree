{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    ydotool
    wev
    xhost
    pulseaudio
    gnome-disk-utility
    sshfs
    brightnessctl
    ddcutil
    qrencode
    gparted

    libnotify
    wl-clipboard
    gnome-calculator
    adwaita-icon-theme

    fastfetch
    tmux
    hyperfine
    git-filter-repo
    yt-dlp
    xclip

    nh
    nvd
    nix-output-monitor
  ];
}
