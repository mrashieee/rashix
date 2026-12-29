# System-wide development toolchain and CLI tools.
{ pkgs, ... }:
{
  # --- Direnv + nix-direnv (per-project devShells) ---
  programs.direnv.enable = true;

  # --- System-wide dev toolchain ---
  environment.systemPackages = with pkgs; [
    # Runtimes
    nodejs_26      # satisfies room-check >=22.9 and current mise Node 26
    python3        # latest (hub scripts, news-desk, orcus-control, shed.py via venv)
    uv
    ruff
    rustc
    cargo

    # Editors
    emacs
    vscode

    # Git / CLI
    git
    gh
    rsync
    git-filter-repo
    ripgrep
    fd
    jq
    fzf
    glow
    pandoc

    # LaTeX (resume builds)
    texliveMedium

    # Media
    ffmpeg

    # OpenCode CLI (cached nixpkgs build); OpenCode Dev desktop stays as the
    # copied AppImage (~/Applications/OpenCode-Dev.AppImage) run via
    # programs.appimage binfmt + ~/.local/bin wrappers. nixpkgs
    # `opencode-desktop` exists but is uncached and would compile from source.
    opencode

    # USB HID helper deps for orcus-control (PyQt6 GUI via python env / uv)
  ];

  # Notes:
  # - Node 22 for room-check if ever needed: `nix shell nixpkgs#nodejs_22`
  #   (only one `node` binary can live in systemPackages).
  # - shed.py (OpenCV 4/5 + MediaPipe, Python 3.11): use `uv` venv with --python 3.11
  #   or a project devShell; see modules/fhs.nix.
  # - orcus-control PyQt6: run with uv or `nix shell nixpkgs#python3Packages.pyqt6`.
  # - mise is not installed system-wide; projects use nix devShells/direnv instead.
}
