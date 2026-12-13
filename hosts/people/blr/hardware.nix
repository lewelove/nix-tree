# HP 255 G5, AMD A6-7310 (Carrizo-L), Radeon R4, 8 GiB DDR3, 500 GB HDD,
# Intel 3165 WiFi, 1366x768 eDP panel.
{ config, lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot = {
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "ahci"
        "ehci_pci"
        "usbhid"
        "usb_storage"
        "sd_mod"
        "sr_mod"
        "sdhci_pci"
      ];
      # KMS in the initrd so the compositor never races the modeset takeover.
      kernelModules = [ "radeon" ];
    };
    kernelModules = [
      "k10temp"
      "btintel"
      "btusb"
    ];
    extraModulePackages = [ ];
    supportedFilesystems = [
      "btrfs"
      "vfat"
    ];

    # 6.7 GiB of RAM and no swap: a tmpfs /tmp is RAM pressure for no reason on
    # a 465 GiB disk.
    tmp = {
      useTmpfs = false;
      cleanOnBoot = true;
    };

    loader = {
      efi.canTouchEfiVariables = true;
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        # Nothing else on the disk to boot.
        useOSProber = false;
        configurationLimit = 10;
        gfxmodeEfi = "1366x768,auto";
      };
    };
  };

  hardware = {
    cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    graphics.enable = true;
    bluetooth.enable = true;
  };

  # 8 GiB installed, 6.7 GiB visible to the OS (the APU takes its carve-out) and
  # no swap partition, so zram is the swap.
  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  powerManagement = {
    enable = true;
    # AMD A6-7310 (Carrizo-L) has no CPPC, so there is no amd_pstate; schedutil
    # keeps the 1.0-2.0 GHz steps responsive without pinning the clock.
    cpuFreqGovernor = "schedutil";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
