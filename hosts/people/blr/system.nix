{ id, lib, ... }:

{
  time.timeZone = lib.mkForce "Asia/Yekaterinburg";

  # The firmware publishes a TPM2 table but no TPM device ever shows up, so
  # every boot waits 90 s in the initrd and another 90 s in userspace for
  # /dev/tpm0 and /dev/tpmrm0. Nothing on this host uses a TPM. Turn both unit
  # sets off; drop these two lines if a TPM is ever enabled in the firmware.
  systemd.tpm2.enable = false;
  boot.initrd.systemd.tpm2.enable = false;

  i18n = {
    defaultLocale = lib.mkForce "en_US.UTF-8";
    extraLocales = [ "ru_RU.UTF-8/UTF-8" ];
  };

  # US and RU layouts, toggled with Alt+Shift. Wayland Cinnamon reads its own
  # gsettings list; the xkb layout is the X11/fallback path.
  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:alt_shift_toggle";
  };

  services.desktopManager.cinnamon.extraGSettingsOverrides = ''
    [org.cinnamon.desktop.input-sources]
    sources=[('xkb', 'us'), ('xkb', 'ru')]
    xkb-options=['grp:alt_shift_toggle']
  '';

  security.sudo.wheelNeedsPassword = true;

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # Single-user host: boot straight to the desktop. The password remains for
  # sudo and the lock screen; replace the initial one after the first boot.
  services.displayManager.autoLogin = {
    enable = true;
    user = id.user;
  };

  users.users.${id.user} = {
    initialPassword = "blr";
  };
}
