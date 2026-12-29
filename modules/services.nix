# System services and host-level tools: Podman, cloudflared, Flatpak host support.
{ pkgs, ... }:
{
  # --- Podman (replaces Docker/Podman containers: cloudflared, node images) ---
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  # cloudflared CLI available for room-check tunnels.
  environment.systemPackages = [ pkgs.cloudflared ];

  # Flatpak host support (user Flatpaks are declared in home/flatpak.nix).
  services.flatpak.enable = true;

  # Notes:
  # - User automation timers (career-refresh, news-desk, project-research,
  #   zapzap-image-rename, room-check-share) live in home/automation/.
}
