# Easy Anti-Cheat Linux v2 + game launchers (rashix)

## What is configured

- `chaotic.cachyos-eac.enable = true` in `modules/eac.nix`.
- `specialisation.eac` boots the CachyOS-signed EAC kernel (7.3.9), signed
  NVIDIA open 620.85.02 modules, lockdown=integrity, module.sig_enforce,
  IOMMU, BPF LSM, kexec disabled, and the `easyanticheat_eos` socket/service.
- The daily NixOS entry keeps the normal 7.4 kernel and OBS virtual camera
  (`v4l2loopback`). The EAC entry intentionally has no v4l2loopback because
  the signed EAC kernel enforces module signatures and has no signed copy.
- The daily kernel is signed with our own `sbctl` db key. The EAC kernel stays
  CachyOS-signed only (never sign it with our key).
- `systemd-boot` is CachyOS-signed; GRUB remains only as the fallback if EAC is
  disabled in the repo.
- `heroic` + GE-Proton are installed for Rocket League on the normal desktop.
- Sober (`org.vinegarhq.Sober`) is already declared in `home/flatpak.nix` for
  Roblox.
- Epic Games Launcher 0.136.1 is in the EAC specialisation (plain nixpkgs,
  because Nyx's overlay pins an older launcher).

## First-time activation (needs firmware interaction)

Keep Secure Boot **disabled** until step 8.

1. Install the new bootloader while Secure Boot is still off:

   ```sh
   cd ~/Projects/rashix
   sudo -v
   sudo nixos-rebuild boot --flake ~/Projects/rashix#rashix --install-bootloader |& nom
   ```

2. Reboot. Confirm the firmware boots systemd-boot (select **Linux Boot
   Manager** if needed) and that the normal NixOS entry boots. Check:

   ```sh
   sudo bootctl status
   ```

3. Create your own Secure Boot keys:

   ```sh
   sudo sbctl create-keys
   ```

4. Install the bootloader again so the hook signs all normal NixOS kernels
   with your db key:

   ```sh
   sudo nixos-rebuild boot --flake ~/Projects/rashix#rashix --install-bootloader |& nom
   sudo bootctl list | grep -E 'NixOS( \(eac\))?'
   ```

   If you also run `sudo sbctl verify`, it may report the CachyOS-signed EAC
   kernel as not signed by your key; that is expected. Only normal entries
   should be signed by your key.

5. Reboot into firmware setup and put Secure Boot into **Setup Mode** (on ASUS
   TUF: Security -> Secure Boot -> Key Management -> clear/delete Secure Boot
   keys or reset to Setup Mode). Keep Secure Boot **disabled** for now. Save and
   boot back into NixOS.

6. Enroll your keys plus Microsoft's certificates, then append Nyx's CachyOS
   EAC CA:

   ```sh
   sudo sbctl enroll-keys --microsoft
   sudo enroll-cachyos-eac
   ```

7. Before turning Secure Boot on, verify that **Linux Boot Manager** is ahead
   of the old `NixOS-boot` GRUB entry in the firmware boot order
   (`sudo efibootmgr -v`). You can reorder it from firmware setup or with
   `sudo efibootmgr -o <comma-separated boot numbers>`.

8. Enable Secure Boot in firmware and boot back into the normal NixOS entry.
   Verify:

   ```sh
   sudo mokutil --sb-state
   sudo bootctl status
   ```

   Also confirm the normal NixOS entry boots and OBS virtual camera/GPU still
   work before moving on.

   `mokutil --sb-state` should report Secure Boot enabled and `bootctl` should
   show systemd-boot as the current boot loader.

9. For Fortnite, choose **NixOS (eac)** in the systemd-boot menu. Verify inside
   the EAC entry:

   ```sh
   cat /sys/kernel/security/lockdown
   cat /proc/cmdline
   systemctl status easyanticheat_eos.socket
   nvidia-smi
   ```

   `/sys/kernel/security/lockdown` should contain `[integrity]`; the kernel
   command line should include `lockdown=integrity`, `module.sig_enforce=1`,
   `intel_iommu=on`, `iommu.passthrough=0`, and
   `sysctl.kernel.kexec_load_disabled=1`.

10. Launch **Epic Games Launcher**, sign in, install Fortnite, and start it.
    Complete EAC's installer prompt. If pkexec fails inside the launcher
    sandbox, rerun the pkexec command from the launcher's log in a desktop
    terminal prefixed with `systemd-run --user --wait --pipe`.

11. After playing, reboot and select the normal NixOS entry. Do not select the
    EAC entry for daily use.

## Other games

- **Roblox**: launch **Sober** from the app menu (already installed as the
  `org.vinegarhq.Sober` Flatpak). It is independent of EAC.
- **Rocket League**: launch **Heroic**, sign into Epic, install Rocket League,
  and choose GE-Proton for the game (Heroic's Wine Manager can install
  GE-Proton-Latest if it is not already listed). Start on the normal desktop;
  if Rocket League reports an EAC/secure-boot error, launch it from the EAC
  entry instead (Heroic is available there too). Steam's compatibility list
  also includes GE-Proton 11-19.

## Recovery

- If Secure Boot rejects an entry, disable Secure Boot in firmware; the old
  `NixOS-boot` GRUB entry is still on the ESP until removed, and systemd-boot
  keeps the previous generations.
- The EAC entry has no OBS virtual camera; use the normal entry for OBS.
