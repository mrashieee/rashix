# OBS virtual camera via v4l2loopback (/dev/video10).
{ config, lib, ... }:
let
  cfg = config.rashix.obsVirtualCamera;
in
{
  options.rashix.obsVirtualCamera.enable = lib.mkEnableOption "OBS virtual camera (v4l2loopback)" // {
    default = true;
  };

  config = lib.mkIf cfg.enable {
    boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
    boot.kernelModules = [ "v4l2loopback" ];
    boot.extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=10 card_label="OBS Virtual Camera" exclusive_caps=1
    '';
  };
}
