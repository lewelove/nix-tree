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

  # She boots to her desktop like Windows did: no login screen on a machine
  # that never leaves the house. The password remains for sudo and the lock
  # screen; set a real one with `passwd` before handing the laptop over.
  services.displayManager.autoLogin = {
    enable = true;
    user = id.user;
  };

  users.users.${id.user} = {
    initialPassword = "blr";
  };
}
