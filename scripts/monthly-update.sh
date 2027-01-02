#!/usr/bin/env bash
# Monthly maintenance for rashix. Run on the NixOS machine, ~once a month.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Updating flake inputs (nixpkgs, home-manager, niri, noctalia, nyx)"
nix flake update

echo "==> Switching to the new system (downloads prebuilt binaries from caches)"
sudo nixos-rebuild switch --flake .#rashix

echo "==> Updating Flatpak apps (Sober, Obsidian, OBS, ...)"
if command -v flatpak >/dev/null 2>&1; then
  flatpak update --noninteractive -y
  if command -v spicetify-flatpak-apply >/dev/null 2>&1; then
    spicetify-flatpak-apply || true
  fi
fi

# Steam, Proton and games update themselves inside Steam.

echo "==> Recent system generations (rollback: pick one with nixos-rebuild switch --rollback)"
nix-env --list-generations -p /nix/var/nix/profiles/system | tail -5
