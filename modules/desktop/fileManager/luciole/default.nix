{ settings, inputs, pkgs, ... }: {

  services.gvfs.enable = true; # Mount, trash, and other functionalities
  environment.sessionVariables.FILE_MANAGER = "luciole";

  home-manager.users.${settings.user.username} = {
    imports = [ inputs.luciole.homeModules.default ];

    # Noctalia renders its live palette into ~/.config/luciole/colors.toml
    # through the user template below ([theme.templates.user.luciole] in
    # home/config/noctalia/config.toml).
    xdg.configFile."noctalia/templates/luciole.toml".source = ./luciole.toml;
    programs.luciole = {
      enable = true;
      package = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        wayland-protocols = pkgs.unstable.wayland-protocols;
      };
      settings = {
        schema_version = 1;
        browser = {
          # Follow Noctalia's palette and dark/light mode from colors.toml.
          color_scheme = "auto";
          # Match Noctalia's [shell] corner_radius_scale.
          corner_radius_scale = 1.3;
        };
      };
    };
  };
}
