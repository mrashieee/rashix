# Cosmic Byte Orcus mouse vendor HID access for orcus-control.
{ ... }:
{
  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="30fa", ATTRS{idProduct}=="1440", TAG+="uaccess"
  '';
}
