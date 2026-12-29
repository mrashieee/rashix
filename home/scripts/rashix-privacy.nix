# Per-app privacy block helper (wraps home/privacy-ctl.py with the Noctalia path).
{ pkgs, noctaliaBin }:
pkgs.writeShellApplication {
  name = "rashix-privacy";
  runtimeInputs = [ pkgs.niri pkgs.python3 pkgs.coreutils ];
  text = ''
    export NOCTALIA_BIN="${noctaliaBin}"
    exec python3 ${../privacy-ctl.py} "$@"
  '';
}
