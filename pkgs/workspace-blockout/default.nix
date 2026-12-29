{ lib, stdenv, wayland, wayland-scanner, wayland-protocols, pkg-config, niri }:
stdenv.mkDerivation {
  pname = "rashix-workspace-blockout";
  version = "1.0.0";

  dontUnpack = true;

  nativeBuildInputs = [ wayland-scanner wayland-protocols pkg-config ];
  buildInputs = [ wayland ];

  buildPhase = ''
    runHook preBuild
    wayland-scanner client-header ${./wlr-layer-shell-unstable-v1.xml} wlr-layer-shell-unstable-v1-client-protocol.h
    wayland-scanner private-code ${./wlr-layer-shell-unstable-v1.xml} wlr-layer-shell-unstable-v1-protocol.c
    wayland-scanner private-code ${wayland-protocols}/share/wayland-protocols/stable/xdg-shell/xdg-shell.xml xdg-shell-protocol.c
    $CC -O2 -Wall -Wextra -I. \
      -DNIRI_BIN="\"${niri}/bin/niri\"" \
      -o rashix-workspace-blockout ${./main.c} \
      wlr-layer-shell-unstable-v1-protocol.c xdg-shell-protocol.c \
      $(pkg-config --cflags --libs wayland-client)
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 rashix-workspace-blockout "$out/bin/rashix-workspace-blockout"
    runHook postInstall
  '';

  meta = {
    description = "Transparent layer-shell overlay that blacks out private workspaces in screen captures";
    mainProgram = "rashix-workspace-blockout";
    platforms = lib.platforms.linux;
  };
}
