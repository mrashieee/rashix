# Make prebuilt / FHS-ish binaries work (nix-ld, envfs, AppImage support).
{ pkgs, ... }:
{
  # --- Make prebuilt / FHS-ish binaries work ---
  # nix-ld: runs dynamically-linked binaries that expect an FHS loader
  # (pip/uv wheels with native code, MediaPipe, Next.js SWC, npm cloudflared, etc.)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      glib
      libGL
      libxkbcommon
      wayland
      libx11
      libxcursor
      libxi
      libxrandr
      libxscrnsaver
      libpulseaudio
      alsa-lib
      nss
      nspr
      atk
      at-spi2-atk
      cups
      pango
      cairo
      gdk-pixbuf
      expat
      dbus
      fontconfig
      freetype
      libsecret
      openssl
    ];
  };

  # envfs: resolves /usr/bin/* through PATH inside the immutable NixOS root
  # (so `#!/usr/bin/python3` and `/usr/bin/env` scripts keep working).
  services.envfs.enable = true;

  # AppImages: registers binfmt handlers so AppImage files run directly,
  # and provides appimage-run. Covers:
  # - ~/AppImages/cisco_packet_tracer_9.0.1_ptsa.appimage (Packet Tracer)
  # - ~/AppImages/shutter_encoder.appimage
  # - ~/Applications/Equibop-*.AppImage, ES-DE_x64.AppImage
  programs.appimage = {
    enable = true;
    binfmt = true;
    # Extra libraries needed by Packet Tracer's AppImage inside appimage-run's FHS
    # environment (otherwise: libpng16.so.16 / libxkbfile.so.1 not found).
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [ pkgs.libpng pkgs.libxkbfile pkgs.jbigkit pkgs.libdeflate ];
    };
  };

  # Notes:
  # - Superwhisper (proprietary): runs via nix-ld/envfs from ~/.local/bin;
  #   disable its self-update timer (immutable /nix/store) and update manually.
  # - OpenCode Dev/Rune AppImages: prefer nixpkgs `opencode` (see dev.nix);
  #   the self-updater cannot modify an AppImage on NixOS.
  # - shed.py (OpenCV + MediaPipe): keep the uv venv; MediaPipe isn't in nixpkgs;
  #   nix-ld + libraries above cover the wheels; an FHS wrapper is the fallback.
}
