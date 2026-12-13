{ ... }:

{
  # A second browser with no proxy and no extensions, for pages that must not
  # go through the tunnel.
  flake.nixosModules.chromium-lan = { ... }: {
    chromium.instances.lan = {
      proxy = null;
      extensions = [ ];
    };
  };
}
