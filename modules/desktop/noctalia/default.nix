{
  settings,
  pkgs,
  inputs,
  lib,
  forge,
  ...
}:
with forge.lib;
{
  imports =
    lib.flatten (
      lib.optional (builtins.pathExists ./plugins) (
        map (name: ./plugins + "/${name}") (
          builtins.filter (lib.hasSuffix ".nix") (builtins.attrNames (builtins.readDir ./plugins))
        )
      )
    )
    ++ [

      ./greeter.nix
    ];

  home-manager.users.${settings.user.username} = {
    imports = [
      inputs.noctalia.homeModules.default
    ];
    home.file = {
      "noctalia/captures/.keep".text = "";
      "noctalia/records/.keep".text = "";
      "noctalia/covers/anime/.keep".text = "";
      "noctalia/covers/manga/.keep".text = "";
      "noctalia/videos/.keep".text = "";
      "noctalia/notes/.keep".text = "";
      # Install Noctalia plugins from inputs
      "noctalia/plugins/notes".source = "${inputs.noctalia-official-plugins}/notes";
      "noctalia/plugins/bongocat".source = "${inputs.noctalia-official-plugins}/bongocat";
    };
    programs.noctalia = {
      enable = true;
      # nixos-26.05 still provides libqalculate 5.10.0, whose Calculator
      # destructor can segfault in GMP; use the upstream-fixed 5.11.0 here.
      package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        libqalculate = pkgs.libqalculate.overrideAttrs (_: {
          version = "5.11.0";
          src = pkgs.fetchFromGitHub {
            owner = "qalculate";
            repo = "libqalculate";
            rev = "v5.11.0";
            hash = "sha256-lwA2faLYUb02FL9lOX+vuv/8pfKbkHWRlS1VnrV+sk4=";
          };
        });
      };
      settings = (
        importDir ./settings {
          inherit
            pkgs
            lib
            settings
            inputs
            ;
        }
      );
    };
  };

  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  environment.systemPackages = with pkgs; [
    # Noctalia screenshot plugin needs this package
    hyprshot
    udiskie
  ];
}
