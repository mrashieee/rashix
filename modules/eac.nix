# Easy Anti-Cheat Linux v2 support (Fortnite / EAC v2 games).
#
# Chaotic Nyx supplies:
#   - a CachyOS-signed kernel + signed NVIDIA open modules,
#   - a CachyOS-signed systemd-boot,
#   - the NixOS plumbing for the EAC host service,
#   - the `eac` boot specialisation with lockdown=integrity, module.sig_enforce,
#     IOMMU, BPF LSM and kexec disabled, and the easyanticheat_eos socket/service.
#
# The daily system keeps the normal 7.4 kernel and v4l2loopback (OBS virtual
# camera). The EAC specialisation uses the 7.3.9 EAC kernel, which enforces
# module signatures and therefore cannot load local v4l2loopback; OBS virtual
# camera is intentionally unavailable inside the EAC boot entry.
{ pkgs, lib, inputs, ... }:
let
  # Nyx's overlay currently pins an older epic-games-launcher (0.130.0).
  # EAC Linux v2 / Fortnite needs the current nixpkgs launcher (0.136.1).
  plainPkgs = import inputs.nixpkgs {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  # Keep the stock systemd package in the system closure; Nyx's module
  # overrides systemd.package with systemd_cachyos-eac, which changes the
  # output hash of many packages that depend on systemd. The signed
  # systemd-boot binary is installed directly in bootloader.nix instead.
  systemd.package = lib.mkForce pkgs.systemd;

  chaotic.cachyos-eac.enable = true;

  environment.systemPackages = with pkgs; [
    sbctl
    sbsigntool
    mokutil
    tpm2-tools
    efibootmgr
    # `enroll-cachyos-eac`: appends Nyx's CachyOS EAC CA to the UEFI db.
    linux_cachyos-eac-bin.enroll
  ];

  specialisation.eac.configuration =
    { config, pkgs, lib, ... }:
    {
      # Base host/kernel.nix pins linuxPackages_cachyos, so force the signed
      # EAC kernel in this specialisation.
      boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;

      # The EAC kernel enforces module signatures and has no v4l2loopback
      # module in its signed package set. Disable only the OBS virtual camera;
      # all other in-tree / signed modules stay available.
      rashix.obsVirtualCamera.enable = lib.mkForce false;

      # Match the signed NVIDIA open modules in the EAC kernel package.
      hardware.nvidia = {
        branch = lib.mkForce "stable";
        open = lib.mkForce true;
      };

      # Official Epic Games Launcher for Fortnite (EAC Linux v2).
      environment.systemPackages = [ plainPkgs.epic-games-launcher ];
    };
}
