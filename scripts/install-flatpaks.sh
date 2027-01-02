#!/usr/bin/env bash
# One-time Flatpak install of the apps carried over from Fedora.
# Run after first boot (flatpak support is enabled in modules/services.nix).
set -euo pipefail

flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

flatpak install --user -y flathub \
  org.vinegarhq.Sober \
  io.mrarm.mcpelauncher \
  org.libretro.RetroArch \
  net.openra.OpenRA \
  community.pathofbuilding.PathOfBuilding \
  com.bambulab.BambuStudio \
  com.obsproject.Studio \
  com.rtosta.zapzap \
  com.spotify.Client \
  im.riot.Riot \
  md.obsidian.Obsidian \
  org.localsend.localsend_app \
  org.nickvision.tubeconverter \
  it.mijorus.gearlever
