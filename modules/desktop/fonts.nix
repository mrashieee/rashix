# Fonts: Noto Sans / Noto Sans Mono, JetBrains Mono for kitty.
{ pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
    ];
    fontconfig.enable = true;
  };
}
