{ ... }:

{
  # User config comes from the dotfiles checkout; keep the host-local overlay
  # small.
  hm = { ... }: {
    xdg.configFile."user-dirs.conf".text = "enabled=False";
  };
}
