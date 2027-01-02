# Shared boot setup: GRUB fallback when EAC is disabled; CachyOS-signed
# systemd-boot for Easy Anti-Cheat Linux v2 when modules/eac.nix is enabled.
# Both NVMe drives sit behind VMD, so the initrd needs vmd + nvme.
{ config, lib, pkgs, ... }:
let
  # minimal.nix does not import the Chaotic module.
  eacEnabled = (config ? chaotic) && config.chaotic.cachyos-eac.enable;
in
{
  boot.initrd.kernelModules = [ "vmd" "nvme" ];
  boot.loader.efi.canTouchEfiVariables = true;

  # Give the boot menu a short pause; the EAC entry is selected from here.
  boot.loader.timeout = 5;

  boot.loader.grub = {
    enable = lib.mkDefault (!eacEnabled);
    efiSupport = true;
    device = "nodev";
    useOSProber = false;       # avoids os-prober noise/errors (USB/ISO probes, mapper globs)
    configurationLimit = 20;   # keep the menu short
  };

  boot.loader.systemd-boot = {
    enable = lib.mkDefault eacEnabled;
    # Each generation has a normal + EAC entry; keep the 2 GiB ESP bounded.
    configurationLimit = lib.mkDefault 10;
  };

  # Secure Boot: the CachyOS-signed systemd-boot trusts our own sbctl db key for
  # normal NixOS kernels. The EAC specialisation kernel is already CachyOS-signed
  # and must NOT be re-signed with our key (EAC rejects dual-signed kernels).
  boot.loader.systemd-boot.extraInstallCommands =
    lib.mkIf eacEnabled ''
      # bootctl installed stock systemd-boot; replace it with Nyx's CachyOS-signed
      # loader (the EFI boot entry already points at /EFI/systemd/systemd-bootx64.efi).
      ${pkgs.coreutils}/bin/install -Dm644 \
        ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed \
        /boot/EFI/systemd/systemd-bootx64.efi
      ${pkgs.coreutils}/bin/install -Dm644 \
        ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed \
        /boot/EFI/BOOT/BOOTX64.EFI

      if [ -f /var/lib/sbctl/keys/db/db.key ] && [ -f /var/lib/sbctl/keys/db/db.pem ]; then
        for entry in /boot/loader/entries/nixos-*.conf; do
          [ -e "$entry" ] || continue
          if ${pkgs.gnugrep}/bin/grep -q '^title .* (eac) ' "$entry"; then
            continue
          fi
          line="$(${pkgs.gnugrep}/bin/grep -m1 '^linux /' "$entry" || true)"
          kernel="''${line#linux /}"
          [ -n "$kernel" ] || continue
          kernel="/boot/$kernel"
          if [ -f "$kernel" ] && ! ${pkgs.sbsigntool}/bin/sbverify --cert /var/lib/sbctl/keys/db/db.pem "$kernel" >/dev/null 2>&1; then
            ${pkgs.sbctl}/bin/sbctl sign --save "$kernel"
          fi
        done
      else
        echo "eac: sbctl keys missing; skipped signing normal NixOS kernels" >&2
      fi
    '';
}
