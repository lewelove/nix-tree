{ id, ... }:

{
  # User config comes from the dotfiles checkout; keep the host-local overlay
  # small.
  hm = { ... }: {
    xdg.configFile."user-dirs.conf".text = "enabled=False";

    # The music library is on the external disk on this host.
    services.mpd.musicDirectory =
      "/run/media/${id.user}/x2000/backup-everything/FB2K/Library Historyfied!";
  };
}
