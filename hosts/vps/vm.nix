# VM-only settings for the local "vps" practice machine.
# Imported alongside ./default.nix by nixosConfigurations.vps in flake.nix.
{ modulesPath, ... }:
{
  imports = [
    (modulesPath + "/virtualisation/qemu-vm.nix")
  ];

  virtualisation = {
    cores = 2;
    memorySize = 4096; # MiB
    diskSize = 20480; # MiB
    graphics = false; # headless: serial console only

    # Reach the guest from the host: ssh -p 2222 deploy@localhost
    forwardPorts = [
      {
        from = "host";
        host.port = 2222;
        guest.port = 22;
      }
      {
        from = "host";
        host.port = 8080;
        guest.port = 80;
      }
    ];
  };

  # Auto-login as deploy on the serial console (ttyS0) for easy practice.
  services.getty.autologinUser = "deploy";
}
