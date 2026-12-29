# Shared filesystem layout on the Micron NVMe (rashix-root btrfs subvolumes,
# rashix-esp for /boot, rashix-swap for swap).
{ ... }:
{
  fileSystems."/" = {
    device = "/dev/disk/by-label/rashix-root";
    fsType = "btrfs";
    options = [ "subvol=@" "compress=zstd" "noatime" ];
  };
  fileSystems."/home" = {
    device = "/dev/disk/by-label/rashix-root";
    fsType = "btrfs";
    options = [ "subvol=@home" "compress=zstd" "noatime" ];
  };
  fileSystems."/nix" = {
    device = "/dev/disk/by-label/rashix-root";
    fsType = "btrfs";
    options = [ "subvol=@nix" "compress=zstd" "noatime" ];
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/rashix-esp";
    fsType = "vfat";
    options = [ "umask=0077" ];
  };
  swapDevices = [ { device = "/dev/disk/by-label/rashix-swap"; } ];
}
