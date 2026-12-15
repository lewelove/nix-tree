{ ... }:

{
  flake.nixosModules.mpd = { ... }: {
    hm = { config, lib, ... }: {
      services.mpd = {
        enable = true;
        # The library sits on a disk, and the disk path differs per host. A host
        # sets its own path; this one is the default.
        musicDirectory = lib.mkDefault "/run/media/${config.home.username}/1000xhome/backup-everything/FB2K/Library Historyfied!";
        dbFile = "${config.home.homeDirectory}/.config/mpd/database";
        dataDir = "${config.home.homeDirectory}/.config/mpd";
        playlistDirectory = "${config.home.homeDirectory}/.config/mpd/playlists";
        network.startWhenNeeded = true;
        extraConfig = ''
          auto_update "yes"

          sticker_file "~/.config/mpd/sticker.sql"

          audio_output {
            type            "pipewire"
            name            "PipeWire Sound Server"
            always_on       "yes"
          }
        '';
      };
    };

    networking.firewall.allowedTCPPorts = [ 6600 ];
  };
}
