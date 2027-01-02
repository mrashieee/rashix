# Run fastfetch on kitty startup (interactive kitty shells only)
if [[ $- == *i* ]] && [[ "$TERM" == "xterm-kitty" ]] && command -v fastfetch &>/dev/null; then
    fastfetch
fi
