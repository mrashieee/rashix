#!/usr/bin/env bash
# Capture fresh README screenshots (run on the rashix desktop session).
# Usage: ./scripts/capture-readme.sh
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p docs/readme/video
GRIM="nix-shell -p grim --run"
shot() { timeout 60 $GRIM "grim docs/readme/$1" >/dev/null 2>&1 || true; }

# 1. Empty desktop (focus an empty workspace first, e.g. workspace 4)
niri msg action focus-workspace 4 >/dev/null 2>&1 || true
sleep 2
shot desktop.png

# 2. Launcher
noctalia msg panel-toggle launcher >/dev/null 2>&1 || true
sleep 2
shot launcher.png
noctalia msg panel-toggle launcher >/dev/null 2>&1 || true

# 3. Control center
noctalia msg panel-toggle control-center >/dev/null 2>&1 || true
sleep 2
shot control-center.png
noctalia msg panel-toggle control-center >/dev/null 2>&1 || true

# 4. fastfetch hero — open Kitty, capture, close.
#    NOTE: redact the "Local IP" line before committing (see README).
kitty --title "rashix — fastfetch" -e bash -c 'fastfetch; echo; read -p "press enter to close" _' >/dev/null 2>&1 &
sleep 5
shot fastfetch.png
niri msg action focus-workspace 3 >/dev/null 2>&1 || true

echo "Captured to docs/readme/ — redact Local IP in fastfetch.png before pushing."
ls -lh docs/readme/