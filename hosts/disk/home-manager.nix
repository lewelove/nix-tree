{ id, ... }:

{
  networking.firewall.allowedTCPPorts = [ 6600 ];

  hm = { config, ... }: {
    xdg.configFile."user-dirs.conf".text = "enabled=False";

    xdg.userDirs = {
      enable = true;
      setSessionVariables = true;
      createDirectories = true;

      desktop = "${config.home.homeDirectory}/Documents";
      music = "${config.home.homeDirectory}/Documents";
      pictures = "${config.home.homeDirectory}/Documents";
      publicShare = "${config.home.homeDirectory}/Documents";
      templates = "${config.home.homeDirectory}/Documents";
      videos = "${config.home.homeDirectory}/Documents";

      download = "${config.home.homeDirectory}/Downloads";
    };

    # Host-local mpd setup (same shape as blr), pointed at the x2000 music library.
    services.mpd = {
      enable = true;
      musicDirectory = "/run/media/${id.user}/x2000/backup-everything/FB2K/Library Historyfied!";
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
}
