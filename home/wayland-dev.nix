# C++ toolchain + Wayland development libraries (custom shell project; see docs/cpp-wayland-shell.md).
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gcc               # clang available via `nix shell nixpkgs#clang` if needed
    cmake
    ninja
    meson
    pkg-config
    gdb
    wayland
    wayland-scanner
    wayland-protocols
    libxkbcommon
    pixman
    cairo
    pango
    glib
    libglvnd
  ];
}
