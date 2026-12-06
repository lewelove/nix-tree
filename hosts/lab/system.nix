{ id, lib, ... }:

{
  system.stateVersion = lib.mkForce "25.11";

  security = {
    acme = {
      acceptTerms = true;
      defaults.email = id.email;
    };

    sudo.wheelNeedsPassword = true;
  };

  systemd = {
    oomd.enable = true;
    sockets.systemd-oomd.enable = true;
  };

  services = {
    getty.autologinUser = lib.mkForce null;
    logrotate.enable = lib.mkForce true;

    openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
    };
  };

  documentation = {
    enable = lib.mkForce true;
    man.enable = lib.mkForce true;
    man.cache.enable = lib.mkForce true;
    nixos.enable = lib.mkForce true;
  };

  users.users.${id.user} = {
    uid = lib.mkForce 1000;
    initialPassword = "lab";

    # The lab also accepts the old ed25519 key. Other hosts take only the new one.
    openssh.authorizedKeys.keys = lib.mkForce (id.sshKeys ++ [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINngwDtUZAiEALEZ1XhPXX221hYqjGSaqWRnvaUnpMXT lewelove@proton.me"
    ]);
  };
}
