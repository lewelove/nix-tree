{ config, lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot = {
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "xhci_hcd"
        "ahci"
        "nvme"
        "usbhid"
        "usb_storage"
        "sd_mod"
        "sr_mod"
      ];
      kernelModules = [ "usb_storage" ];
    };

    kernelModules = [ "kvm-intel" "msr" ];
    extraModulePackages = [ ];
    supportedFilesystems = [
      "btrfs"
      "vfat"
      "nfs"
      "ntfs"
    ];
    kernelParams = [
      "btusb.enable_autosuspend=0"
      "bluetooth.disable_ertm=1"
    ];
    loader = {
      efi.canTouchEfiVariables = false;
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        efiInstallAsRemovable = true;
        useOSProber = false;
        configurationLimit = 10;
        gfxmodeEfi = "1920x1080,2560x1440,auto";
      };
    };
  };

  hardware = {
    cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    uinput.enable = true;
    ksm.enable = true;

    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Experimental = true;
          AutoEnable = true;
          AutoConnect = true;
          UserspaceHID = true;
          ControllerMode = "bredr";
          Enable = "Source,Sink,Media,Socket";
        };
        Policy = {
          AutoEnable = true;
          ReconnectAttempts = 7;
          ReconnectInterval = 2;
        };
      };
    };

    graphics.enable = true;
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = "performance";
    cpufreq = {
      min = 3600000;
      max = 3600000;
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };
}
