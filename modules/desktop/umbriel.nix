{
  settings,
  pkgs,
  inputs,
  ...
}:
{
  programs.umbriel.enable = true;

  home-manager.users.${settings.user.username} = {
    imports = [
      inputs.umbriel.homeModules.default
    ];

    programs.umbriel = {
      enable = true;
      settings = {
        general.autostart = [ "noctalia" ];
        layout.gap = 5;
        input.keyboard.layout = "us";
      };
    };

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = settings.common.cursor.package;
      name = settings.common.cursor.name;
      size = settings.common.cursor.size;
    };
  };

  environment.systemPackages = [
    pkgs.kitty
  ];
}
