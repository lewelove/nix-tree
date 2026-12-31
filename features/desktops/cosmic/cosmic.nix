{ ... }:

{
  flake.nixosModules.cosmic = { lib, ... }: {
    services = {
      # LightDM is an X11 program, and the COSMIC module uses the X keyboard
      # data for XWayland. Keep the X server on.
      xserver.enable = true;

      desktopManager.cosmic = {
        enable = true;
        xwayland.enable = true;
      };

      # LightDM auto-login starts this session at boot.
      displayManager.defaultSession = lib.mkDefault "cosmic";
    };
  };
}
