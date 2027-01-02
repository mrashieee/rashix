# Fortnite + Rocket League + Roblox on rashix — phone guide

Machine: NixOS 27.05, gen 87, kernel 7.4.0-cachyos, Secure Boot OFF.
Repo: ~/Projects/rashix

Rules:
- Keep Secure Boot OFF until Phase 5.
- Do phases in order. Verify after each reboot before continuing.
- Nothing here permanently bricks the laptop.
- Charger plugged in. First build: ~570 MiB download, 10-30 min.

---

## Phase 0 — Prep (optional edit)

```sh
cd ~/Projects/rashix
sed -i 's/configurationLimit = lib.mkDefault 5;/configurationLimit = lib.mkDefault 10;/' hosts/rashix/bootloader.nix
grep -n configurationLimit hosts/rashix/bootloader.nix
```

Expect line: configurationLimit = lib.mkDefault 10;

This keeps more boot entries on the 2G ESP (each generation = normal + EAC entry).

If Windows/BitLocker exists anywhere, back up its recovery key now.

---

## Phase 1 — First rebuild + new bootloader (Secure Boot still OFF)

```sh
cd ~/Projects/rashix
sudo -v
sudo nixos-rebuild boot --flake ~/Projects/rashix#rashix --install-bootloader |& nom
```

Wait for it to finish. This installs:
- CachyOS-signed systemd-boot (replaces GRUB as default)
- NixOS (eac) specialisation entry
- sbctl, mokutil, enroll-cachyos-eac, efibootmgr
- Heroic (Rocket League), GE-Proton in Steam
- Epic Games Launcher (EAC entry only)

Reboot:

```sh
sudo systemctl reboot
```

At boot menu: pick "Linux Boot Manager" if asked (F8/boot menu key on ASUS).
Boot the NORMAL NixOS entry (not eac yet).

Verify (all should pass before Phase 2):

```sh
sudo bootctl list
sudo bootctl list | grep -E 'NixOS( \(eac\))?'
command -v sbctl heroic enroll-cachyos-eac
nvidia-smi
```

Expect:
- bootctl list shows normal NixOS + NixOS (eac) entries
- all 3 tool paths printed
- nvidia-smi shows your RTX 4060

If you only see 1 entry types, the rebuild did not install — stop and check.
This is the check you asked about: 1 entry before rebuild = normal,
2 entry types after rebuild + reboot into systemd-boot = correct.

---

## Phase 2 — Create keys + sign normal kernels

```sh
sudo sbctl create-keys
```

Back up keys immediately:

```sh
sudo cp -a /var/lib/sbctl/keys ~/sbctl-keys-backup
sudo chown -R $USER ~/sbctl-keys-backup
```

Sign normal kernels (bootloader hook does this; EAC kernel skipped on purpose):

```sh
sudo nixos-rebuild boot --flake ~/Projects/rashix#rashix --install-bootloader |& nom
sudo bootctl list | grep -E 'NixOS( \(eac\))?'
```

Note: `sbctl verify` may flag the EAC kernel as not signed by your key.
That is EXPECTED. EAC kernel is CachyOS-signed. Never sign it yourself.

---

## Phase 3 — Firmware: Setup Mode (Secure Boot still OFF)

```sh
sudo systemctl reboot --firmware-setup
```

In BIOS (ASUS TUF):
Security -> Secure Boot -> Key Management
-> clear/delete Secure Boot keys, OR reset to Setup Mode.
Leave Secure Boot DISABLED.
Save and exit. Boot back into normal NixOS.

Check:

```sh
sudo mokutil --sb-state
```

Expect: Secure Boot disabled (correct at this stage).

---

## Phase 4 — Enroll keys

```sh
sudo sbctl enroll-keys --microsoft
sudo enroll-cachyos-eac
sudo efibootmgr -v
```

Expect in efibootmgr -v:
"Linux Boot Manager" ahead of old "NixOS-boot" (GRUB).

If wrong order, fix it:

```sh
sudo efibootmgr -o <comma-separated Boot numbers, Linux Boot Manager first>
```

Use the Boot numbers shown by `efibootmgr -v` above.

---

## Phase 5 — Enable Secure Boot (only now)

```sh
sudo systemctl reboot --firmware-setup
```

BIOS: Security -> Secure Boot -> Enable.
Save. Boot NORMAL NixOS entry.

Verify:

```sh
sudo mokutil --sb-state
sudo bootctl status
nvidia-smi
ls /dev/video10
```

Expect:
- Secure Boot enabled
- bootctl shows systemd-boot
- GPU works
- /dev/video10 exists (OBS virtual camera on normal entry)

If "Secure Boot violation" / invalid signature:
Do NOT panic. Reboot to firmware, disable Secure Boot, boot normal NixOS,
redo Phase 4. Check efibootmgr order + enrollment happened AFTER Setup Mode.

---

## Phase 6 — Fortnite (EAC entry ONLY)

Reboot -> systemd-boot menu -> pick "NixOS (eac)".

Verify inside EAC entry:

```sh
cat /sys/kernel/security/lockdown
cat /proc/cmdline
systemctl status easyanticheat_eos.socket
nvidia-smi
ls -l /usr/local/bin/easyanticheat_eos
```

Expect:
- lockdown contains [integrity]
- cmdline has: lockdown=integrity, module.sig_enforce=1, intel_iommu=on,
  iommu.passthrough=0, sysctl.kernel.kexec_load_disabled=1
- no OBS virtual camera in this entry (expected, by design)
- if easyanticheat_eos.socket failed or binary missing: stop, note output,
  report it. Known possible issue on ephemeral-root machines.

Then:
1. Launch Epic Games Launcher from app menu.
2. Sign in.
3. Install Fortnite. Pick install path with room if prompted:
   /home has 201G free, /mnt/data has 226G free.
4. Start Fortnite. Complete EAC installer prompt.
5. If pkexec fails inside launcher: copy pkexec command from launcher log,
   rerun in desktop terminal prefixed with:
   systemd-run --user --wait --pipe

After playing: reboot, pick NORMAL NixOS entry for daily use.
Do not use EAC entry for everyday work/streaming. No OBS cam there.

---

## Phase 7 — Rocket League (normal entry)

Boot normal entry. Launch Heroic. Sign into Epic.
Install Rocket League.
Set Wine version to GE-Proton:
Heroic Wine Manager -> install GE-Proton-Latest if not listed.
(GE-Proton 11-19 also in Steam compat list.)

If Rocket League says EAC/Secure Boot error:
launch it from the EAC entry instead. Heroic exists in both entries.

Alternative: Steam also has GE-Proton now, if you own it on Steam.

---

## Phase 8 — Roblox (any time, independent)

Launch Sober from app menu.
Package: org.vinegarhq.Sober 1.8.0 (already installed).
No rebuild, no Secure Boot needed. Works today on gen 87.

---

## Troubleshooting

Signature violation / black screen:
firmware setup -> disable Secure Boot -> boot old GRUB "NixOS-boot"
-> recheck Phase 4.

nvidia-smi fails in EAC entry:
journalctl -b -p err | tail -50

easyanticheat_eos.socket failed:
systemctl status easyanticheat_eos.socket
ls -l /usr/local/bin/easyanticheat_eos
Report both outputs before retrying Fortnite.

Boot stuck / wrong entry:
At boot menu pick Linux Boot Manager, then NORMAL NixOS entry.
Do not pick (eac) for daily use.

---

## Full rollback (undo everything)

1. Firmware setup: disable Secure Boot.
2. Boot old GRUB "NixOS-boot" entry.
3. In repo set: chaotic.cachyos-eac.enable = false in modules/eac.nix
4. Rebuild:

```sh
cd ~/Projects/rashix
sudo nixos-rebuild boot --flake ~/Projects/rashix#rashix --install-bootloader |& nom
```

---

Checklist (tick off):

[ ] Phase 0 optional limit edit done / skipped
[ ] Phase 1 first rebuild finished, no errors
[ ] Phase 1 rebooted, normal entry boots under systemd-boot
[ ] Phase 1 bootctl list shows normal + (eac), tools found, nvidia-smi ok
[ ] Phase 2 sbctl create-keys done, backup copied
[ ] Phase 2 second rebuild done
[ ] Phase 3 firmware Setup Mode, Secure Boot still OFF
[ ] Phase 4 enroll-keys --microsoft + enroll-cachyos-eac done
[ ] Phase 4 efibootmgr -v: Linux Boot Manager first
[ ] Phase 5 Secure Boot ON, normal entry boots, mokutil enabled
[ ] Phase 5 nvidia-smi + /dev/video10 ok on normal entry
[ ] Phase 6 booted (eac), lockdown=[integrity], cmdline checks pass
[ ] Phase 6 Epic launcher sign-in, Fortnite installed + launched
[ ] Phase 7 Rocket League in Heroic + GE-Proton launches
[ ] Phase 8 Sober/Roblox launches