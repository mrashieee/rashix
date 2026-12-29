# Nix daemon settings for the full system: binary caches and garbage collection.
{ ... }:
{
  nix.settings = {
    auto-optimise-store = true;

    # Binary caches so updates download prebuilt packages instead of compiling.
    substituters = [
      "https://cache.nixos.org"
      "https://niri.cachix.org"
      "https://noctalia.cachix.org"
      "https://nyx-cache.chaotic.cx/"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
    ];
  };

  # Monthly is the update cadence: lockfile moves only when we run scripts/monthly-update.sh.
  # GC keeps the last 30 days of generations for instant rollback.
  nix.gc = {
    automatic = true;
    dates = "monthly";
    options = "--delete-older-than 30d";
  };
}
