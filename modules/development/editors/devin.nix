{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # devin-desktop
    unstable.devin-desktop
  ];
}
