{
  settings,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf;
in
mkIf (settings.modules.camera.enable) {
  programs = {
    droidcam.enable = false; # camera
  };
  environment.systemPackages = with pkgs; [
   # droidcam
    #guvcview
  ];
}
