# VPS server configuration.
#
# This file contains only server-side settings, so it can be reused as-is
# on a real Hetzner VPS later. VM-only settings (sizing, port forwarding,
# console auto-login) live in ./vm.nix and are only used by the local
# `nixosConfigurations.vps` flake output.
{ pkgs, lib, ... }:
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
    # ssh-keygen -t ed25519 -f ~/.ssh/vps_lab -C vps-lab
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIMla6t95nBZWurvoObQtUnb+u2LfBjOcr1RRZxHjMfU vps-lab"
    ];
  };

  # --- Caddy ---
  services.caddy = {
    enable = true;
    extraConfig = ''
      http://lye.localhost {
        reverse_proxy 127.0.0.1:3000
      }
      http://hello.localhost {
        reverse_proxy 127.0.0.1:3001
      }
    '';
  };

  # --- Nuxt app ---
  systemd.services =
    lib.mapAttrs
      (name: port: {
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        environment = {
          HOST = "127.0.0.1";
          PORT = toString port;
        };
        serviceConfig = {
          User = "deploy";
          WorkingDirectory = "/home/deploy/apps/${name}";
          ExecStart = "${pkgs.nodejs_24}/bin/node /home/deploy/apps/${name}/server/index.mjs";
          Restart = "on-failure";
          RestartSec = 5;
        };
      })
      {
        lye = 3000;
        hello = 3001;
      };

  # PRACTICE ONLY: passwordless sudo for the wheel group so the local VM is
  # easy to experiment with. Do NOT reuse this on a real server — remove it
  # (or set `wheelNeedsPassword = true`) before deploying to Hetzner.
  security.sudo.wheelNeedsPassword = false;
}
