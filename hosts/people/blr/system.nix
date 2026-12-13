{ id, lib, ... }:

{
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
