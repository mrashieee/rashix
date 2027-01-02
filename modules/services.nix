# System services and host-level tools: Podman, cloudflared, Flatpak, CUPS printing.
{ pkgs, ... }:
let
  cupsPatched = pkgs.cups.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./patches/cups-raster-multiline.patch ];
  });
in
{
  # --- Podman (replaces Docker/Podman containers: cloudflared, node images) ---
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  # cloudflared CLI available for room-check tunnels.
  environment.systemPackages = [ pkgs.cloudflared pkgs.system-config-printer ];

  # Flatpak host support (user Flatpaks are declared in home/flatpak.nix).
  services.flatpak.enable = true;

  # Local SearXNG for free local web search in OpenCode (bound to localhost).
  services.searx = {
    enable = true;
    settings = {
      general = {
        instance_name = "rashix";
        contact_url = "https://github.com/mrashieee/rashix";
      };
      server = {
        bind_address = "127.0.0.1";
        port = 8888;
        secret_key = "rashix-local-searxng-only-not-a-secret";
        limiter = false;
      };
      search = {
        formats = [ "html" "json" ];
      };
      # Remove engines that fail to load or are blocked from this host.
      use_default_settings = {
        engines = {
          remove = [ "ahmia" "torch" "wikidata" "duckduckgo" ];
        };
      };
      engines = [
        { name = "mojeek"; disabled = false; inactive = false; }
        { name = "mwmbl"; disabled = false; }
      ];
    };
    limiterSettings = {
      botdetection = {
        ipv4_prefix = 32;
        ipv6_prefix = 48;
        trusted_proxies = [ "127.0.0.0/8" "::1" ];
      };
    };
  };

  # Work around CUPS/libcups 2.4.21 regression: cupsRasterReadPixels returns 0
  # for multi-line reads, which makes legacy Epson ESC/P-R jobs print blank pages.
  # Upstream fix: OpenPrinting/cups PR #1876 (merged for 2.4.x after 2.4.21).
  # Apply the CUPS raster patch only to the printing stack instead of
  # overriding pkgs.cups globally (which forces rebuilding all Qt/KDE/etc.).
  nixpkgs.overlays = [
    (final: prev: {
      cups-filters = prev.cups-filters.override {
        cups = prev.cups.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./patches/cups-raster-multiline.patch ];
        });
      };
    })
  ];

  # --- Printing (CUPS) ---
  # Dynamic printer handling: no hardcoded queue, URI, model or default printer.
  # CUPS discovers attached printers (lpinfo -v); Epson ESC/P-R PPDs are exposed
  # to system-config-printer / lpadmin for whatever Epson printer is connected.
  services.printing = {
    enable = true;
    browsing = true;
    webInterface = false;
    package = cupsPatched;
    drivers = [ (pkgs.epson-escpr.override { cups = cupsPatched; }) ];
  };

  # Notes:
  # - User automation timers (career-refresh, news-desk, project-research,
  #   zapzap-image-rename, room-check-share) live in home/automation/.
}
