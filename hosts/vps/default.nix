# VPS server configuration.
#
# This file contains only server-side settings, so it can be reused as-is
# on a real Hetzner VPS later. VM-only settings (sizing, port forwarding,
# console auto-login) live in ./vm.nix and are only used by the local
# `nixosConfigurations.vps` flake output.
{ ... }:
{
  networking.hostName = "vps";

  # Matches the nixos-26.05 channel pinned in flake.lock.
  system.stateVersion = "26.05";

  # --- SSH ---
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # --- Firewall ---
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22 # SSH
      80 # HTTP
    ];
  };

  # --- Deploy user ---
  users.users.deploy = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBUfcNn4oid911pXtLPTlh0NgpWKju0VfYPN2ORRTpxj softeng"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAPL2qGRfQ+jce9AGByJDVyLh1AyGZHc1nymtuPY4typ softeng-vps"
    ];
  };

  # --- Caddy ---
  services.caddy = {
    enable = true;
    # Catch-all site on port 80. `extraConfig` is raw Caddyfile inserted at
    # the top level; a virtualHosts."" entry doesn't work because it
    # generates a site block with an empty address, which Caddy rejects.
    extraConfig = ''
      :80 {
        respond "Hello from my VPS"
      }
    '';
  };

  # PRACTICE ONLY: passwordless sudo for the wheel group so the local VM is
  # easy to experiment with. Do NOT reuse this on a real server — remove it
  # (or set `wheelNeedsPassword = true`) before deploying to Hetzner.
  security.sudo.wheelNeedsPassword = false;
}
