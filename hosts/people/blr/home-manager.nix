{ ... }:

{
  # There is no dotfiles checkout on this host, so every module it imports must
  # bring its own config. Keep the per-user surface here small.
  hm = { ... }: {
    xdg.configFile."user-dirs.conf".text = "enabled=False";
  };
}
