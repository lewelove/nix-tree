{ pkgs, id, ... }:

{
  # Temporary first-boot password; change with `passwd` after verifying boot.
  users.users.${id.user}.initialPassword = "disk";

  rebuild.proxy = "";

  systemd = {
    oomd.enable = true;
    sockets.systemd-oomd.enable = true;
    oomd.enableUserSlices = true;

    services.disable-bd-prochot = {
      description = "Disable BD PROCHOT CPU Throttling Bug";
      after = [
        "multi-user.target"
        "suspend.target"
        "hibernate.target"
        "hybrid-sleep.target"
      ];
      wantedBy = [
        "multi-user.target"
        "suspend.target"
        "hibernate.target"
        "hybrid-sleep.target"
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.msr-tools}/bin/wrmsr -a 0x1FC 0x38005c";
      };
    };
  };

  services = {
    blueman.enable = true;

    udev.extraRules = ''
      KERNEL=="uinput", GROUP="uinput", MODE="0660"
      KERNEL=="event*", GROUP="input", MODE="0660"
      KERNEL=="hidraw*", KERNELS=="*057E:2009*", MODE="0660", TAG+="uaccess"
      KERNEL=="hidraw*", KERNELS=="*045E:02FD*", MODE="0660", TAG+="uaccess"
      KERNEL=="hidraw*", KERNELS=="*045E:0B13*", MODE="0660", TAG+="uaccess"
    '';
  };

  programs = {
    ssh.startAgent = true;
    dconf.enable = true;
    fuse.userAllowOther = true;
  };

  fileSystems."/run/media/${id.user}/x2000" = {
    device = "/dev/disk/by-uuid/e2873f44-a0b2-4c05-9e8a-d14e9cade796";
    fsType = "btrfs";
    options = [ "nofail" "compress=zstd" "noatime" "x-gvfs-show" ];
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    FREETYPE_PROPERTIES = "truetype:interpreter-version=40 cff:no-stem-darkening=0 autofitter:no-stem-darkening=0";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_MENU_PREFIX = "plasma-";
    GTK_USE_PORTAL = "1";
  };
}
