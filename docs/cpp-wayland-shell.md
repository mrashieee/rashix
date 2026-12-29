# Building your own Wayland desktop shell in C++ — learning path

Goal: eventually replace/extend Noctalia with a shell you write yourself (layer-shell bar,
widgets, launcher, notifications, tray). Start with a single bar window, then add IPC and widgets.
Noctalia itself is a native Wayland/OpenGL C++ shell — its source is the best worked example.

## 0. Prereqs (already in `home/wayland-dev.nix`)

`gcc`, `clang`, `cmake`, `ninja`, `meson`, `pkg-config`, `gdb`,
`wayland`, `wayland-scanner`, `wayland-protocols`, `libxkbcommon`, `pixman`, `cairo`, `pango`, `glib`, `libglvnd`.

For a quick sandbox: `nix develop` in a project with a `flake.nix` or `nix shell nixpkgs#gcc nixpkgs#wayland nixpkgs#wayland-protocols ...`.

## 1. Wayland fundamentals (do this first, ~1 week)

- **The Wayland Book** — https://wayland-book.com (free; read chapters 1–9: wiring, globals, buffers, subcompositors, seat, xdg-shell, shared memory, EGL). You need `wl_display`, `wl_registry`, `wl_surface`, `wl_buffer`, `wl_seat`, `wl_callback`, and how `wl_surface.commit` works.
- **Wayland protocol docs** — https://wayland.freedesktop.org/docs/html/ (client API reference) and https://gitlab.freedesktop.org/wayland/wayland-protocols (XML protocol sources).
- **libwayland client API** — `wayland-client.h`, `wl_display_roundtrip`, listeners via `wl_proxy_add_listener`, and `wayland-scanner` code generation from XML (`private-code` + `client-header`).
- **Buffer sharing** — start with `wl_shm` + `mmap` + `wl_shm_pool` for CPU rendering (cairo-exported ARGB8888 or manual buffers), then move to EGL/GLES2 for GPU rendering (`wayland-egl`, `eglCreateWindowSurface`, `eglSwapBuffers` with frame callbacks).

## 2. Shell protocols (what a desktop shell needs beyond an app)

- **wlr-layer-shell-unstable-v1** — the protocol for panels/bars/docks/OSDs/wallpapers. XML: https://github.com/swaywm/wlr-protocols/blob/master/unstable/wlr-layer-shell-unstable-v1.xml. Key calls: `get_layer_surface`, `set_anchor`, `set_exclusive_zone`, `set_size`, `set_keyboard_interactivity` (for launcher/search), `set_namespace`.
- **xdg-shell** — normal floating windows (launcher, settings, popups). Popups need `xdg_popup` with `xdg_positioner` + grab; this is the fiddly part of dropdown menus/tooltips.
- **xdg-output / wlr-output-management** — output names, scaling, transforms (useful for per-monitor bars).
- **ext-workspace-v1** — cross-compositor workspace list; Niri also has its own IPC (`NIRI_SOCKET`, `niri msg --json event-stream`) which gives workspaces, windows, focused output, and events.
- **wlr-screencopy / ext-image-copy-capture** — screenshots/wallpaper preview, if you want them.
- **layer-shell notes**: anchor+margin for bar positioning, exclusive zone reserves space so tiled windows don't overlap the bar (Noctalia uses this), `set_keyboard_interactivity = exclusive` for the launcher, and handle output hot-plug (`wl_output` global add/remove).

## 3. Reference code to read (in this order)

1. **Noctalia** — https://github.com/noctalia-dev/noctalia — native Wayland/OpenGL C++ shell (bars, launcher, notifications, control center). Read how it sets up layer surfaces, its compositor abstraction (Niri/Hyprland/Sway/ext-workspace), and its IPC (`noctalia msg`).
2. **Luciole** — https://github.com/noctalia-dev/luciole — same authors' C++ Wayland file manager + portal backend; shows meson layout, xdg-shell toplevels, popups, and MIME/portal integration.
3. **Umbriel** — https://github.com/noctalia-dev/umbriel — their small wlroots-based Wayland compositor (good for seeing the server side of layer-shell / xdg-shell).
4. **Waybar** — https://github.com/Alexays/Waybar — C++/GTK layer-shell bar with many widget patterns (signal handling, module architecture, exclusive zone).
5. **swaybar / swaybg** — https://github.com/swaywm/sway — minimal C layer-shell examples in `swaybar/` and `swaybg/`.
6. **wlroots tinywl** — https://gitlab.freedesktop.org/wlroots/wlroots/-/tree/master/tinywl — tiny compositor; read the layer-shell/xdg-shell handling to understand what the server expects.
7. **wl-clipboard** — https://github.com/bugaevc/wl-clipboard — clean, small C Wayland client example.
8. **xwayland-satellite** — https://github.com/Supreeeme/xwayland-satellite — Rust, but excellent reference for recent Wayland client/protocol usage.

## 4. Building blocks for a shell (pick in this order)

- **Config**: TOML (`tomlplusplus`) or KDL; watch + reload via inotify (`inotify-tools` API) — Noctalia hot-reloads TOML.
- **Rendering**: cairo for CPU text/shapes; Pango/cairo for text (fontconfig); `libxkbcommon` for key handling; GLES2/EGL for effects/blur.
- **Bar widgets v1**: clock (date/time), workspace indicator, active window title, battery (UPower D-Bus or `/sys/class/power_supply`), network (NetworkManager D-Bus), volume (PipeWire/wpctl or libpulse), brightness (logind/`/sys/class/backlight`).
- **D-Bus integration** (via `sd-bus` or `sdbus-c++`):
  - StatusNotifierItem + DBusMenu (system tray, `org.kde.StatusNotifierWatcher`)
  - MPRIS (`org.mpris.MediaPlayer2.*`) for media widget
  - Notifications (`org.freedesktop.Notifications`) if you don't delegate to Noctalia/mako/dunst
  - UPower, NetworkManager, BlueZ as above
- **IPC**: Unix socket in `$XDG_RUNTIME_DIR`, line-based commands like `myshell msg panel-toggle launcher`; CLI subcommand in the same binary.
- **Layer surface layout**: one layer surface per output for the bar; margin/anchors per `[bar.<monitor>]` config; recreate on output change.

## 5. Milestone plan

1. **M0 — blank bar**: connect `wl_display`, list globals, bind `wl_compositor` + `wl_shm` + `wlr-layer-shell`, create a 34px top layer surface with an exclusive zone, paint a solid color with cairo, commit, handle frame callback. Run it inside Niri.
2. **M1 — clock**: Pango/cairo text, 1s timer, redraw on frame callback.
3. **M2 — workspaces**: connect to Niri IPC (`NIRI_SOCKET`), parse `niri msg --json workspaces` + subscribe to `event-stream`, redraw highlights; click to switch workspace via `niri msg action focus-workspace N`.
4. **M3 — system widgets**: read battery/network/volume via D-Bus or small helper commands; click actions.
5. **M4 — launcher**: keyboard-interactive layer surface or xdg-toplevel + xdg_popup; search `.desktop` entries from XDG data dirs; launch via `GDesktopAppInfo` (glib) or your own parser.
6. **M5 — tray/media/notifications**: StatusNotifierItem host, MPRIS, notification daemon or delegate.
7. **M6 — config + IPC + Nix packaging**: TOML config, `myshell msg ...`, meson install; package as a derivation and add to `home.packages`.

## 6. Build & test loop

```sh
# minimal meson project
meson setup build
ninja -C build
./build/myshell
# while niri runs, inspect layer surfaces/namespaces:
niri msg layers
```

- Use `WAYLAND_DEBUG=1 ./build/myshell` to see protocol traffic.
- Use `wev` (nixpkgs: `wev`) to inspect keys/input events.
- Log with `wl_display` error handling; a protocol error kills the client — check stderr.
- Add an xdg-shell toplevel early for a settings/launcher window (popups only work relative to an existing surface).

## 7. When to use compositor-provided features vs build your own

- Workspaces/windows: prefer `ext-workspace-v1` + Niri IPC (compositor-specific but stable) over screen scraping.
- Wallpaper: layer-shell background surface (Noctalia's backend layer) or compositor background.
- Lock screen: `ext-session-lock-v1` is significantly more involved (separate process, PAM); defer until the bar is stable.
- Blur: `ext-background-effects-v1` if compositor supports (Niri 26.04+); otherwise skip.
