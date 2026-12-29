#!/usr/bin/env python3
"""Read Niri binds from the active config and print a grouped hotkey list.

Used by the `niri-hotkeys` viewer (fzf in a floating kitty window). The viewer
calls this script on startup and again whenever the config file changes.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path

DEFAULT_CONFIG = (
    Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config"))
    / "niri"
    / "config.kdl"
)

CATEGORY_ORDER = [
    "Launcher & apps",
    "Workspaces & chat",
    "Screenshots & privacy",
    "Live overlays",
    "Windows & layout",
    "Monitors",
    "Audio & brightness",
]

LAYOUT_PREFIXES = (
    "focus-",
    "move-",
    "consume-",
    "expel-",
    "set-",
    "switch-preset",
    "reset-window",
    "toggle-window",
    "switch-focus",
    "center-column",
    "swap-window",
    "maximize-window",
    "fullscreen-window",
    "toggle-overview",
    "close-window",
    "quit",
)

ANSI_HEADER = "\x1b[1;38;2;217;163;115m"
ANSI_KEY = "\x1b[1;38;2;236;235;232m"
ANSI_RESET = "\x1b[0m"


def find_matching_brace(text: str, open_index: int) -> int:
    depth = 0
    in_string = False
    escaped = False
    for i in range(open_index, len(text)):
        ch = text[i]
        if in_string:
            if escaped:
                escaped = False
            elif ch == "\\":
                escaped = True
            elif ch == '"':
                in_string = False
            continue
        if ch == '"':
            in_string = True
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i
    raise ValueError("unbalanced braces in Niri config")


def parse_entry(header: str, body: str) -> dict[str, str] | None:
    parts = header.split(None, 1)
    if not parts:
        return None
    key = parts[0]
    if key.startswith('"'):
        try:
            key = json.loads(key)
        except json.JSONDecodeError:
            key = key.strip('"')
    props = parts[1] if len(parts) > 1 else ""
    if "hotkey-overlay-title=null" in props:
        return None

    title = None
    match = re.search(r'hotkey-overlay-title=("(?:\\.|[^"\\])*")', props)
    if match:
        try:
            title = json.loads(match.group(1))
        except json.JSONDecodeError:
            title = match.group(1).strip('"')

    action = ""
    if body:
        action = body.split(None, 1)[0].rstrip(";")
    if not title:
        title = action.replace("-", " ").capitalize() if action else key
    return {"key": key, "title": title, "action": action}


def parse_binds(text: str) -> list[dict[str, str]]:
    match = re.search(r"(?m)^[ \t]*binds[ \t]*\{", text)
    if not match:
        return []
    open_index = text.find("{", match.start())
    close_index = find_matching_brace(text, open_index)
    block = text[open_index + 1 : close_index]

    entries: list[dict[str, str]] = []
    i = 0
    while i < len(block):
        while i < len(block) and block[i].isspace():
            i += 1
        if i >= len(block):
            break

        start = i
        in_string = False
        escaped = False
        open_brace = -1
        j = i
        while j < len(block):
            ch = block[j]
            if in_string:
                if escaped:
                    escaped = False
                elif ch == "\\":
                    escaped = True
                elif ch == '"':
                    in_string = False
            else:
                if ch == '"':
                    in_string = True
                elif ch == "{":
                    open_brace = j
                    break
            j += 1
        if open_brace == -1:
            break

        close_brace = find_matching_brace(block, open_brace)
        entry = parse_entry(
            block[start:open_brace].strip(), block[open_brace + 1 : close_brace].strip()
        )
        if entry:
            entries.append(entry)
        i = close_brace + 1
    return entries


def category_for(key: str, action: str, title: str) -> str:
    lowered = title.lower()
    if key.startswith(("XF86Audio", "XF86MonBrightness")):
        return "Audio & brightness"
    if any(word in lowered for word in ("screenshot", "annotate", "screen-share")):
        return "Screenshots & privacy"
    if key in {"Mod+E", "Mod+Alt+E", "Mod+Alt+L"} or (
        key.startswith("Mod+Alt+Shift+") or key.startswith("Mod+Alt+")
    ):
        if key != "Mod+Alt+V":
            return "Live overlays"
    if (
        "workspace" in action
        or "workspace" in lowered
        or key in {"Mod+Shift+D", "Mod+Shift+W"}
    ):
        return "Workspaces & chat"
    if "monitor" in action:
        return "Monitors"
    if action.startswith(LAYOUT_PREFIXES):
        return "Windows & layout"
    return "Launcher & apps"


def format_list(entries: list[dict[str, str]], use_ansi: bool) -> str:
    grouped: dict[str, list[dict[str, str]]] = {name: [] for name in CATEGORY_ORDER}
    for entry in entries:
        category = category_for(entry["key"], entry["action"], entry["title"])
        grouped.setdefault(category, []).append(entry)

    width = max((len(entry["key"]) for entry in entries), default=0)
    lines: list[str] = []
    for category in CATEGORY_ORDER:
        items = sorted(grouped.get(category, []), key=lambda item: item["key"])
        if not items:
            continue
        if use_ansi:
            lines.append(f"{ANSI_HEADER}── {category} ──{ANSI_RESET}")
        else:
            lines.append(f"── {category} ──")
        for item in items:
            key = item["key"].ljust(width)
            if use_ansi:
                lines.append(f"{ANSI_KEY}{key}{ANSI_RESET}  {item['title']}")
            else:
                lines.append(f"{key}  {item['title']}")
    return "\n".join(lines) + ("\n" if lines else "")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--config",
        default=os.environ.get("NIRI_CONFIG", str(DEFAULT_CONFIG)),
        help="path to Niri's config.kdl",
    )
    parser.add_argument("--ansi", action="store_true", help="emit ANSI-styled output")
    args = parser.parse_args()

    try:
        text = Path(args.config).read_text(encoding="utf-8")
    except OSError as error:
        print(f"niri-hotkeys: cannot read {args.config}: {error}", file=sys.stderr)
        raise SystemExit(1)

    sys.stdout.write(format_list(parse_binds(text), args.ansi))


if __name__ == "__main__":
    main()
