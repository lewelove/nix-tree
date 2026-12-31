{ ... }:

{
  flake.nixosModules.cosmic = { lib, pkgs, ... }:
    let
      # COSMIC runs this command for the lock action and for the lock after
      # screen blanking. This no-op turns every lock path off. The command is
      # patched from the packaged default, so new actions stay in the file.
      no-lock-actions = pkgs.runCommand "cosmic-system-actions-no-lock" { } ''
        mkdir -p "$out/share/cosmic/com.system76.CosmicSettings.Shortcuts/v1"
        substitute ${pkgs.cosmic-settings-daemon}/share/cosmic/com.system76.CosmicSettings.Shortcuts/v1/system_actions \
          "$out/share/cosmic/com.system76.CosmicSettings.Shortcuts/v1/system_actions" \
          --replace-fail 'LockScreen: "loginctl lock-session"' 'LockScreen: "true"'
      '';
    in
    {
      environment.systemPackages = [
        pkgs.wl-clipboard
        # Shadow the system default so the lock screen never opens.
        (lib.hiPrio no-lock-actions)
      ];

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

        # The COSMIC module turns on gnome-keyring by default. Auto-login hands
        # PAM no password, so the keyring stays locked and asks for one. Nobody
        # on this desktop types a password for secrets, so keep it off.
        gnome.gnome-keyring.enable = lib.mkForce false;
      };
    };
}
