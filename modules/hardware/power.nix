# Laptop power, thermals, firmware updates and SSD trimming.
{ ... }:
{
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;
  services.fstrim.enable = true;
}
