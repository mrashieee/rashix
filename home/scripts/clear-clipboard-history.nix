# Clear Noctalia's encrypted clipboard history once Noctalia is ready at login,
# so clipboard history is session-only unless the user pins entries.
{ pkgs, noctaliaBin }:
pkgs.writeShellScript "rashix-clear-clipboard-history" ''
  for _ in $(seq 1 30); do
    if "${noctaliaBin}" msg status >/dev/null 2>&1; then
      "${noctaliaBin}" msg clipboard-clear >/dev/null 2>&1 || true
      break
    fi
    sleep 1
  done
''
