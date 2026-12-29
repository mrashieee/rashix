# Hardware support for rashix (ASUS TUF F15, Intel Iris Xe + RTX 4060):
# firmware, audio, network/Bluetooth, graphics, laptop power, ASUS extras,
# OBS virtual camera and the Orcus mouse udev rule.
{ ... }:
{
  imports = [
    ./firmware.nix
    ./audio.nix
    ./network.nix
    ./graphics.nix
    ./power.nix
    ./asus.nix
    ./obs-virtual-camera.nix
    ./orcus-mouse.nix
  ];
}
