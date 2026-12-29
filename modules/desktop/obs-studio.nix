# Native OBS + the plugins that were loaded in the Fedora Flatpak.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    (obs-studio.withPlugins (plugins: with plugins; [
      obs-aitum-multistream
      obs-plugin-countdown
      obs-move-transition
      obs-pipewire-audio-capture
      obs-source-record
      obs-backgroundremoval
    ]))
  ];
}
