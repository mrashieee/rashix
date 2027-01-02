# Full-system storage extras: core filesystems, zram swap, and the Crucial SSD
# mounted at /mnt/data.
{ ... }:
{
  imports = [ ./filesystems.nix ];

  zramSwap.enable = true;

  # Extra 465G Crucial SSD (formerly Fedora) as general data storage.
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-label/rashix-data";
    fsType = "btrfs";
    options = [ "compress=zstd" "noatime" "nofail" ];
  };
  systemd.tmpfiles.rules = [
    "d /mnt/data 0755 rashocean users -"
  ];
}
