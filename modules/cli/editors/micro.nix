{ settings, lib, pkgs, ... }: {
  environment.systemPackages = with pkgs;
    [
      micro # Modern and intuitive terminal-based text editor
    ];

  home-manager.users.${settings.user.username} = {
    xdg.configFile."micro/colorschemes/OneHalfDark.micro".source = ./OneHalfDark.micro;
    xdg.configFile."micro/settings.json".text = ''
      {
        "colorscheme": "OneHalfDark"
      }
    '';
  };
}
