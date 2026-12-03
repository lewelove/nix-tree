{ id, pkgs, ... }: {
  hm.programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      # lab = {
      #   HostName = "192.168.1.100";
      #   User = id.user;
      # };
      box = {
        HostName = "127.0.0.1";
        Port = 2223;
        User = id.user;
        IdentityFile = "~/.ssh/id_mldsa44_ed25519";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    ydotool
    wev
    xhost
    pulseaudio
    gnome-disk-utility
    sshfs
    mesa-demos
    waffle
    apitrace
    cryptsetup
    brightnessctl
    ddcutil
    toml2json
    qrencode
    gparted

    libnotify
    nemo
    wl-clipboard
    gnome-calculator
    gnome-clocks
    nicotine-plus
    peazip
    tor-browser

    fastfetch
    tmux
    hyperfine
    git-filter-repo
    taplo
    yt-dlp
    monolith
    android-tools

    python3

    distrobox

    flac
    flac2all
    mediainfo
    imagemagick
    roomeqwizard
    transmission_4
    ffmpeg
    intermodal
    aria2
    umu-launcher
    prismlauncher

    nwg-look
    adwaita-icon-theme

    nh
    nvd
    nix-output-monitor

    love
    libreoffice
  ];
}
