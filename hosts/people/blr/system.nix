{ id, lib, pkgs, ... }:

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
    # LANG is what GTK, Qt and most programs read to pick a language.
    defaultLocale = lib.mkForce "ru_RU.UTF-8";
    # English stays installed, so LC_ALL=en_US.UTF-8 still works per command.
    extraLocales = [ "en_US.UTF-8/UTF-8" ];
  };

  # gettext checks LANGUAGE before LANG. "ru:en" means Russian first, English
  # as the fallback when a program has no Russian translation.
  environment.sessionVariables.LANGUAGE = "ru:en";

  # RU first, then US, toggled with Alt+Shift. XWayland starts with this
  # layout, so X11 programs follow it. COSMIC keeps its own input source list
  # in COSMIC Settings, so set the same layouts there after the first boot.
  services.xserver.xkb = {
    layout = "ru,us";
    options = "grp:alt_shift_toggle";
  };

  # MPD writes to the PipeWire output, so this host needs the sound server.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  fonts.packages = with pkgs; [
    noto-fonts-color-emoji
    # Alacritty's config names this font explicitly.
    commit-mono
    nerd-fonts.commit-mono
  ];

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

  # No login screen: LightDM starts the desktop session at boot. This needs
  # autoLogin on and a zero autoLogin.timeout, which is the default.
  services.xserver.displayManager.lightdm.greeter.enable = false;

  # The 2 TB external disk, mounted by UUID. nofail keeps boot working when
  # the disk is unplugged.
  fileSystems."/run/media/${id.user}/x2000" = {
    device = "/dev/disk/by-uuid/e2873f44-a0b2-4c05-9e8a-d14e9cade796";
    fsType = "btrfs";
    options = [ "nofail" "compress=zstd" "noatime" "x-gvfs-show" ];
  };

  users.users.${id.user} = {
    initialPassword = "blr";
  };
}
