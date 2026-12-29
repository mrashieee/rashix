# CachyOS kernel from Chaotic-Nyx (cache wired via chaotic.nixosModules.default).
{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_cachyos;
}
