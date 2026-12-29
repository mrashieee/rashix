#!/usr/bin/env bash
# Copy selected Steam games and/or the Steam profile/login data from the
# read-only Fedora home mount into the NixOS Steam library. Run with Steam closed.
#
#   steam-import.sh --list
#   steam-import.sh --profile --compatdata 2694490 238960 291550
#   steam-import.sh --profile --compatdata --userdata 105600
set -euo pipefail

FEDORA_HOME="${FEDORA_HOME:-/mnt/fedora-home/rashocean}"
STEAM_ROOT_SRC="${FEDORA_STEAM:-$FEDORA_HOME/.local/share/Steam}"
STEAM_ROOT_DST="${NIXOS_STEAM:-$HOME/.local/share/Steam}"
SRC="${FEDORA_STEAMAPPS:-$STEAM_ROOT_SRC/steamapps}"
DST="${NIXOS_STEAMAPPS:-$STEAM_ROOT_DST/steamapps}"
if [[ "$SRC" == */steamapps ]]; then SRC_ROOT="${SRC%/steamapps}"; else SRC_ROOT="$(dirname "$SRC")"; fi
if [[ "$DST" == */steamapps ]]; then DST_ROOT="${DST%/steamapps}"; else DST_ROOT="$(dirname "$DST")"; fi

field() {
  local key="$1" file="$2"
  sed -n "s/^[[:space:]]*\"${key}\"[[:space:]]*\"\(.*\)\"/\1/p" "$file" | head -n 1
}

usage() {
  cat <<'EOF'
Usage:
  steam-import.sh --list
  steam-import.sh [--profile] [--compatdata] [--userdata] APPID [APPID...]

Options:
  -l, --list       List games in the Fedora library with sizes and AppIDs.
  --profile        Import Steam profile/login/settings: config/ (minus htmlcache),
                   local.vdf, userdata/, ~/.steam/registry.vdf, and the library
                   folder list (missing library paths are dropped). Existing
                   NixOS Steam profile files are backed up first.
  --compatdata     Also copy steamapps/compatdata/<APPID> (Wine prefix/saves).
  --userdata       Also copy Steam userdata (settings/cloud config, ~10 MB).
  -h, --help       Show this help.

The source mount must be present:
  /mnt/fedora-home  (read-only Fedora home, configured in hosts/rashix/default.nix)
EOF
}

filter_libraryfolders() {
  local src="$1" dst="$2"
  python3 - "$src" "$dst" <<'PY'
import os, re, sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding="utf-8", errors="replace").read().splitlines()
start = next((i for i, l in enumerate(lines) if l.strip() == "{"), None)
if start is None:
    sys.exit(0)
depth = 0
end = None
for i in range(start, len(lines)):
    depth += lines[i].count("{") - lines[i].count("}")
    if depth == 0:
        end = i
        break
body = lines[start + 1:end]
entries = []
i = 0
while i < len(body):
    m = re.match(r'^\s*("(?:\\.|[^"])*")\s*$', body[i])
    if m and i + 1 < len(body) and body[i + 1].strip() == "{":
        key = m.group(1)
        j = i + 1
        d = 0
        block = []
        while j < len(body):
            block.append(body[j])
            d += body[j].count("{") - body[j].count("}")
            if d == 0:
                j += 1
                break
            j += 1
        pm = re.search(r'"path"\s+"([^"]+)"', "\n".join(block))
        if not pm or os.path.isdir(pm.group(1)):
            entries.append([key] + block)
        i = j
    else:
        i += 1
out = ['"libraryfolders"', '{']
for e in entries:
    out.append("\t" + e[0])
    out.extend(e[1:])
out.append('}')
os.makedirs(os.path.dirname(dst), exist_ok=True)
open(dst, "w", encoding="utf-8").write("\n".join(out) + "\n")
PY
}

import_profile() {
  if [[ ! -d "$SRC_ROOT/config" ]]; then
    echo "error: no Steam config directory at $SRC_ROOT/config" >&2
    exit 1
  fi
  local stamp backup found=0
  stamp=$(date +%Y%m%d-%H%M%S)
  backup="$HOME/.local/share/Steam.pre-profile-$stamp"
  for item in config local.vdf userdata; do
    if [[ -e "$DST_ROOT/$item" ]]; then
      mkdir -p "$backup"
      cp -a "$DST_ROOT/$item" "$backup/"
      found=1
    fi
  done
  if [[ -f "$HOME/.steam/registry.vdf" ]]; then
    mkdir -p "$backup/.steam"
    cp -a "$HOME/.steam/registry.vdf" "$backup/.steam/"
    found=1
  fi
  if (( found )); then
    echo "==> Backed up existing NixOS Steam profile bits to $backup"
  fi
  mkdir -p "$DST_ROOT/config" "$DST_ROOT/userdata"
  echo "==> Steam profile/login data"
  rsync -aHA --exclude='htmlcache/' --info=stats2 "$SRC_ROOT/config/" "$DST_ROOT/config/"
  rsync -aHA --info=stats2 "$SRC_ROOT/userdata/" "$DST_ROOT/userdata/"
  if [[ -f "$SRC_ROOT/local.vdf" ]]; then
    cp -a "$SRC_ROOT/local.vdf" "$DST_ROOT/local.vdf"
  fi
  if [[ -f "$FEDORA_HOME/.steam/registry.vdf" && -d "$HOME/.steam" ]]; then
    cp -a "$FEDORA_HOME/.steam/registry.vdf" "$HOME/.steam/registry.vdf"
  fi
  if [[ -f "$SRC/libraryfolders.vdf" ]]; then
    mkdir -p "$DST"
    filter_libraryfolders "$SRC/libraryfolders.vdf" "$DST/libraryfolders.vdf"
    cp -a "$DST/libraryfolders.vdf" "$DST_ROOT/config/libraryfolders.vdf"
  fi
  echo "  imported profile/login data (loginusers.vdf, config.vdf, local.vdf, userdata)"
}

list_apps() {
  if [[ ! -d "$SRC" ]]; then
    echo "error: source Steam library not found at $SRC" >&2
    exit 1
  fi
  printf '%-10s %10s  %-9s %s\n' APPID SIZE "IN NIXOS" NAME
  local f id name size inst state bytes
  for f in "$SRC"/appmanifest_*.acf; do
    [[ -e "$f" ]] || continue
    id=${f##*appmanifest_}; id=${id%.acf}
    name=$(field name "$f")
    inst=$(field installdir "$f")
    bytes=$(field SizeOnDisk "$f"); bytes=${bytes:-0}
    size=$(numfmt --to=iec-i --suffix=B --format='%.1f' "$bytes" 2>/dev/null || echo "$bytes")
    if [[ -f "$DST/appmanifest_${id}.acf" ]]; then state=yes; else state=no; fi
    [[ -d "$SRC/common/$inst" ]] || state="${state} (missing dir)"
    printf '%-10s %10s  %-9s %s\n' "$id" "$size" "$state" "$name"
  done | sort -k2 -h
}

with_profile=0
with_compat=0
with_userdata=0
list_only=0
ids=()
for arg in "$@"; do
  case "$arg" in
    -l|--list) list_only=1 ;;
    --profile) with_profile=1 ;;
    --compatdata) with_compat=1 ;;
    --userdata) with_userdata=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "error: unknown option $arg" >&2; usage; exit 2 ;;
    *) ids+=("$arg") ;;
  esac
done

if (( list_only || ${#ids[@]} == 0 && ! with_profile )); then
  list_apps
  exit 0
fi

if pgrep -x steam >/dev/null 2>&1; then
  echo "error: Steam is running. Close it before copying." >&2
  exit 1
fi
for cmd in rsync numfmt python3; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "error: $cmd not found in PATH" >&2; exit 1; }
done
if [[ ! -d "$SRC" ]]; then
  echo "error: source Steam library not found at $SRC" >&2
  exit 1
fi

mkdir -p "$DST/common"
if (( with_profile )); then
  import_profile
fi

for id in "${ids[@]}"; do
  manifest="$SRC/appmanifest_${id}.acf"
  if [[ ! -f "$manifest" ]]; then
    echo "error: no manifest for AppID $id in $SRC" >&2
    exit 1
  fi
  name=$(field name "$manifest")
  inst=$(field installdir "$manifest")
  echo "==> $name ($id)"
  if [[ -n "$inst" && -d "$SRC/common/$inst" ]]; then
    mkdir -p "$DST/common/$inst"
    rsync -aHA --info=stats2 "$SRC/common/$inst/" "$DST/common/$inst/"
  else
    echo "warning: $SRC/common/$inst not found; copying manifest only" >&2
  fi
  cp -a "$manifest" "$DST/"
  if (( with_compat )) && [[ -d "$SRC/compatdata/$id" ]]; then
    mkdir -p "$DST/compatdata/$id"
    echo "  copying compatdata/$id"
    rsync -aHA --info=stats2 "$SRC/compatdata/$id/" "$DST/compatdata/$id/"
  fi
  echo "  done: $name"
done

if (( with_userdata )); then
  if [[ -d "$SRC_ROOT/userdata" ]]; then
    mkdir -p "$DST_ROOT/userdata"
    echo "==> Steam userdata"
    rsync -aHA --info=stats2 "$SRC_ROOT/userdata/" "$DST_ROOT/userdata/"
  else
    echo "warning: $SRC_ROOT/userdata not found; skipping userdata" >&2
  fi
fi
echo "Imported ${#ids[@]} app(s) into $DST"
