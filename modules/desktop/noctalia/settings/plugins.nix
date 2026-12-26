{ inputs, ... }: {
  plugins = {
    enabled = [
      "aristides/udiskie"
      "nightwatch75/todo"
      "noctalia/screen_recorder"
      "noctalia/wallhaven"
      "dotnetrob/cat"
      "nikolaj-zwergius/iio_lock"
      "thepunkoff/pomodoro"
      "samuelskovbakke/calculator-plus"
      "oldirtty/color_picker"
      "nzlov/daily-wallpaper"
      "liamwh/emoji-picker"
    ];

    # Every source is pinned by Nix (flake inputs or this repo), so noctalia
    # must never try to update them itself.
    auto_update = "none";

    source = [
      {
        enabled = true;
        name = "official";
        kind = "path";
        location = toString inputs.noctalia-official-plugins;
      }
      {
        enabled = true;
        name = "community";
        kind = "path";
        location = toString inputs.noctalia-community-plugins;
      }
      {
        enabled = true;
        name = "local";
        kind = "path";
        location = toString inputs.noctalia-plugins;
      }
    ];
  };
  plugin_settings = {
    "aristides/udiskie" = {
      enable_notifications = false;
    };
    "dotnetrob/cat" = {
      panel_open_near_click = false;
      panel_position = "top_left";
    };
    "noctalia/screen_recorder" = {
      directory = "~/noctalia/records";
      replay_duration = 60;
      replay_enabled = true;
      video_source = "focused";
    };
  };
}
