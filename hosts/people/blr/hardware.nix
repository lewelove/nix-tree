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

    # No swap on this host: a tmpfs /tmp would only add RAM pressure.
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

  # No swap partition: zram is the swap.
  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = "schedutil";
    cpufreq = {
      min = 2000000;
      max = 2000000;
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
