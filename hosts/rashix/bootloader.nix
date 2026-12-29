# Shared boot setup: GRUB with editable entries, plus Intel VMD in the initrd
# (both NVMe drives sit behind VMD, so without it the initrd cannot see rashix-root).
{ ... }:
{
  boot.initrd.kernelModules = [ "vmd" "nvme" ];

  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = false;       # avoids os-prober noise/errors (USB/ISO probes, mapper globs)
    configurationLimit = 20;   # keep the menu short
  };
}
