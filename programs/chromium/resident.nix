{ ... }:

{
  # Keep the default browser alive at login. The extensions and the web apps
  # need a running process. Only the Hyprland host wants this, which is what
  # the service environment says.
  flake.nixosModules.chromium-resident = { ... }: {
    chromium.instances.default = {
      backgroundService = true;
      serviceEnvironment = [ "XDG_CURRENT_DESKTOP=Hyprland" ];
    };
  };
}
