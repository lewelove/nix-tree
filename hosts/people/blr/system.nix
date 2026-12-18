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
    # Russian is the default language: this sets LANG for the session, and
    # LANG is what GTK, Qt, Cinnamon and most programs read to pick a language.
    defaultLocale = lib.mkForce "ru_RU.UTF-8";
    # English stays installed, so LC_ALL=en_US.UTF-8 still works per command.
    extraLocales = [ "en_US.UTF-8/UTF-8" ];
  };

  # gettext checks LANGUAGE before LANG. "ru:en" means Russian first, English
  # as the fallback when a program has no Russian translation.
  environment.sessionVariables.LANGUAGE = "ru:en";

  # RU first, then US, toggled with Alt+Shift. The gsettings list below is
  # what the Cinnamon session applies; this xkb layout is what the X server
  # starts with. Both have to name the layouts in the same order.
  services.xserver.xkb = {
    layout = "ru,us";
    options = "grp:alt_shift_toggle";
  };

  # Wayland Cinnamon draws a broken pointer on this GPU. X11 hands the cursor
  # to the X server instead of the compositor. Delete this line to go back.
  services.displayManager.defaultSession = "cinnamon";

  services.desktopManager.cinnamon.extraGSettingsOverrides = ''
    [org.cinnamon.desktop.input-sources]
    sources=[('xkb', 'ru'), ('xkb', 'us')]
    xkb-options=['grp:alt_shift_toggle']

    # No lock screen and no blanking on idle: the session idle timer stays off,
    # so the screensaver never starts on its own.
    [org.cinnamon.desktop.session]
    idle-delay=0

    [org.cinnamon.desktop.screensaver]
    idle-activation-enabled=false
    lock-enabled=false

    # No screen dim, no lock after resume. Lid close stays suspend.
    [org.cinnamon.settings-daemon.plugins.power]
    idle-dim-ac=false
    idle-dim-battery=false
    lock-on-suspend=false
    sleep-inactive-ac-type='nothing'
    sleep-inactive-battery-type='nothing'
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
