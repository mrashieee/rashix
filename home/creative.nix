# Creative extras on top of krita/blender/godot/kdenlive/obs (home/apps.nix).
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    inkscape        # SVG / vector illustration
    darktable       # RAW photo develop + catalogue
    upscayl         # AI upscaling (Vulkan, runs on the RTX 4060)
    pixelorama      # pixel art + frame animation
    audacity        # audio editing
  ];
}
