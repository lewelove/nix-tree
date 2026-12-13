# Clean install: Windows and the whole previous partition table are dropped.
#
# Layout:
#   ESP  1 GiB  vfat   -> /boot        (kernels + GRUB, 1 MiB aligned)
#   root 100%   btrfs  -> @ / @home /home @nix /nix
#
# No swap partition (zram is the swap) and no LUKS. See the host README.
{ ... }:

{
  disko.devices.disk.main = {
    device = "/dev/disk/by-id/ata-TOSHIBA_MQ01ABF050_X6PGPDVKT";
    type = "disk";
    destroy = true;
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              "@" = {
                mountpoint = "/";
                mountOptions = [ "compress=zstd" "noatime" "space_cache=v2" ];
              };
              "@home" = {
                mountpoint = "/home";
                mountOptions = [ "compress=zstd" "noatime" "space_cache=v2" ];
              };
              "@nix" = {
                mountpoint = "/nix";
                mountOptions = [ "compress=zstd" "noatime" "space_cache=v2" ];
              };
            };
          };
        };
      };
    };
  };
}
