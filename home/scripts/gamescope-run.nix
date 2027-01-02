{ pkgs }:
pkgs.writeShellScriptBin "gamescope-run" ''
  # Launch a game through GameMode + gamescope + MangoHud.
  # Use as Steam launch option: gamescope-run %command%
  exec gamemoderun gamescope --mangoapp -W 1920 -H 1080 -r 144 --adaptive-sync -- "$@"
''
