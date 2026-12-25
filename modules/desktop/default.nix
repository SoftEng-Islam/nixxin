{
  settings,
  lib,
  pkgs,
  ...
}:
{
  imports = lib.optionals (settings.modules.desktop.enable or false) [
    # ./crafting-apps
    ./appimage.nix
    ./dconf.nix
    ./fileManager
    ./hyprland
    ./image_viewer.nix
    ./KeePassXC.nix
    ./keyring.nix
    ./noctalia
    ./mdbook.nix
    # ./openrgb.nix
    ./polkit.nix
    ./qt_gtk.nix
    ./quickShell.nix
    ./screenshot.nix
    ./tools.nix
    ./xdg.nix
  ];
  environment.systemPackages = with pkgs; [
    # Open Source Electronics Design Automation suite
    kicad
  ];
}
