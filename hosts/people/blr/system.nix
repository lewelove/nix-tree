{ id, lib, ... }:

{
  time.timeZone = lib.mkForce "Asia/Yekaterinburg";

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
