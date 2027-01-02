#!/usr/bin/env python3
"""Per-app screenshot/screen-share privacy block control for Niri + Noctalia.

State is stored in ~/.local/state/rashix/privacy-apps.json and rendered into
the Niri include ~/.local/state/rashix/privacy-blockout.kdl. Blocked apps get
`block-out-from "screen-capture"` plus a red/amber border so the window itself
shows that it is hidden from screenshots and screen sharing.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

STATE_PATH = os.path.expanduser("~/.local/state/rashix/privacy-apps.json")
KDL_PATH = os.path.expanduser("~/.local/state/rashix/privacy-blockout.kdl")
DEFAULT_BLOCKED = ["equibop", "com.rtosta.zapzap", "obs"]

BLOCKED_ACTIVE = "#ff7a70"
BLOCKED_INACTIVE = "#9e4a43"


def notify(summary: str, body: str) -> None:
    noctalia = os.environ.get("NOCTALIA_BIN") or shutil.which("noctalia")
    if not noctalia:
        return
    try:
        subprocess.run(
            [noctalia, "msg", "notification-show", summary, body],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=False,
        )
    except OSError:
        pass


def normalize(apps: list[str]) -> list[str]:
    return sorted({a.strip().lower() for a in apps if isinstance(a, str) and a.strip()})


def save_state(blocked: list[str]) -> None:
    os.makedirs(os.path.dirname(STATE_PATH), exist_ok=True)
    tmp = f"{STATE_PATH}.tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        json.dump({"blocked": normalize(blocked)}, fh, indent=2)
        fh.write("\n")
    os.replace(tmp, STATE_PATH)


def load_state() -> list[str]:
    if os.path.exists(STATE_PATH):
        try:
            data = json.loads(open(STATE_PATH, encoding="utf-8").read())
            return normalize(data.get("blocked", []))
        except (OSError, ValueError):
            pass

    # Migrate the previous global on/off include if it exists.
    blocked = list(DEFAULT_BLOCKED)
    if os.path.exists(KDL_PATH):
        try:
            old = open(KDL_PATH, encoding="utf-8", errors="replace").read()
            if "rashix-privacy-off" in old:
                blocked = []
        except OSError:
            pass
    blocked = normalize(blocked)
    save_state(blocked)
    return blocked


def kdl_rules(blocked: list[str]) -> str:
    lines = [
        "// Managed by rashix-privacy. Mod+Shift+P toggles the focused app.",
        "// Blocked apps are hidden from screenshots/screencasts and have a red border.",
    ]
    if not blocked:
        lines.append("// rashix-privacy: no blocked apps")
    for app in blocked:
        pattern = f"(?i)^{re.escape(app)}$"
        lines.extend(
            [
                "",
                "window-rule {",
                f"    match app-id={json.dumps(pattern)}",
                '    block-out-from "screen-capture"',
                "    border {",
                f'        active-color "{BLOCKED_ACTIVE}"',
                f'        inactive-color "{BLOCKED_INACTIVE}"',
                "    }",
                "}",
            ]
        )
    return "\n".join(lines) + "\n"


def write_kdl(blocked: list[str]) -> None:
    os.makedirs(os.path.dirname(KDL_PATH), exist_ok=True)
    fd, tmp = tempfile.mkstemp(
        prefix=".privacy-", dir=os.path.dirname(KDL_PATH), text=True
    )
    with os.fdopen(fd, "w", encoding="utf-8") as fh:
        fh.write(kdl_rules(blocked))
    os.chmod(tmp, 0o644)
    os.replace(tmp, KDL_PATH)


def reload_niri() -> bool:
    try:
        result = subprocess.run(
            ["niri", "msg", "action", "load-config-file"],
            capture_output=True,
            text=True,
            check=False,
        )
    except OSError:
        return False
    if result.returncode != 0:
        sys.stderr.write(result.stderr)
        return False
    return True


def focused_window() -> tuple[str | None, str | None]:
    try:
        result = subprocess.run(
            ["niri", "msg", "--json", "windows"],
            capture_output=True,
            text=True,
            check=True,
        )
        windows = json.loads(result.stdout)
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        sys.stderr.write(f"could not query niri windows: {error}\n")
        return None, None
    for window in windows:
        if window.get("is_focused"):
            return window.get("app_id") or "unknown", window.get("title") or ""
    return None, None


def apply(blocked: list[str], app: str, reload: bool = True) -> str:
    key = app.lower()
    if key in blocked:
        blocked.remove(key)
        state = "visible"
    else:
        blocked.append(key)
        blocked.sort()
        state = "blocked"
    save_state(blocked)
    write_kdl(blocked)
    if reload:
        reload_niri()
    return state


def main() -> int:
    args = sys.argv[1:]
    command = args[0] if args else "toggle"
    blocked = load_state()

    if command in ("init", "sync"):
        save_state(blocked)
        write_kdl(blocked)
        return 0

    if command == "list":
        for app in blocked:
            print(app)
        return 0

    if command == "status":
        app, _ = focused_window()
        if not app:
            print("no focused window")
            return 0
        state = "blocked" if app.lower() in blocked else "visible"
        print(f"{app}: {state}")
        return 0

    if command in ("on", "off", "toggle-app"):
        if len(args) < 2:
            sys.stderr.write(f"usage: rashix-privacy {command} APPID\n")
            return 2
        app = args[1]
        key = app.lower()
        if command == "on":
            if key not in blocked:
                blocked.append(key)
                blocked.sort()
                save_state(blocked)
                write_kdl(blocked)
                reload_niri()
            state = "blocked"
        elif command == "off":
            if key in blocked:
                blocked.remove(key)
                save_state(blocked)
                write_kdl(blocked)
                reload_niri()
            state = "visible"
        else:
            state = apply(blocked, app)
        notify("Privacy block", f"{app}: {state} in screenshots and screen share")
        print(f"privacy block: {app}: {state}")
        return 0

    if command == "toggle":
        app, _ = focused_window()
        if not app or app == "unknown":
            notify("Privacy block", "No focused application window")
            print("privacy block: no focused window")
            return 0
        state = apply(blocked, app)
        if state == "blocked":
            body = f"{app}: hidden from screenshots and screen share (red border)"
        else:
            body = f"{app}: visible in screenshots and screen share"
        notify("Privacy block", body)
        print(f"privacy block: {app}: {state}")
        return 0

    sys.stderr.write(
        "usage: rashix-privacy {toggle|status|list|on APPID|off APPID|init|sync}\n"
    )
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
