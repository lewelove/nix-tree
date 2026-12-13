{ ... }:

{
  # The baseline every host with a browser gets: enable it, pass the flags we
  # always want. A setting that is true for only one machine does not go here.
  flake.nixosModules.chromium = { ... }: {
    chromium = {
      enable = true;

      baseArgs = [
        "--test-type"
        "--extension-mime-request-handling=always-prompt-for-install"
        "--no-default-browser-check"
        "--restore-last-session"
        "--force-dark-mode"
        "--hide-scrollbars"
        "--hide-fullscreen-exit-ui"
        "--force-color-profile=srgb"
      ];

      # The private network block is off so pages on public origins can reach
      # services on private addresses. The color manager protocol is broken on
      # Wayland.
      disableFeatures = [
        "BlockInsecurePrivateNetworkRequests"
        "WaylandWpColorManagerV1"
      ];
    };
  };
}
