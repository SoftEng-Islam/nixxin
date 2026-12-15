{
  settings,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf;
in
mkIf (settings.modules.virtualization.enable or false) {
  # ----------------------------------------------
  # ---- virtualisation
  # ----------------------------------------------
  virtualisation = {
    spiceUSBRedirection.enable = false; # for virt-manager usb forwarding
    libvirtd = {
      enable = true; # for qemu/kvm VMs in virt-manager
      allowedBridges = [
        "nm-bridge"
        "virbr0"
      ];
      qemu.runAsRoot = true;
    };
    podman.enable = true;
  };

  programs.virt-manager.enable = true;
  users.users.softeng.extraGroups = [ "libvirtd" ];
}
