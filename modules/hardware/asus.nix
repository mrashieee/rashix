# ASUS TUF extras: fan curves, keyboard backlight and GPU switching.
{ ... }:
{
  services.asusd.enable = true;
  programs.rog-control-center.enable = true;
  services.supergfxd.enable = true;
}
