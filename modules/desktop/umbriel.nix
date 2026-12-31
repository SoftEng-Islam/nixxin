{
  settings,
  pkgs,
  inputs,
  lib,
  ...
}:
let
  numberKeys = [
    "1"
    "2"
    "3"
    "4"
    "5"
    "6"
    "7"
    "8"
    "9"
    "0"
  ];

  numberedBinds =
    prefix: action:
    builtins.listToAttrs (
      lib.imap0 (index: key: {
        name = "${prefix}${key}";
        value = "${action} --index ${toString (index + 1)}";
      }) numberKeys
    );
in
{
  programs.umbriel.enable = true;

  home-manager.users.${settings.user.username} = {
    imports = [
      inputs.umbriel.homeModules.default
    ];

    programs.umbriel = {
      enable = true;
      settings = {
        general = {
          mod_key = "Super";
          autostart = [
            "noctalia"
            "${pkgs.wl-clipboard-rs}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store"
            "${pkgs.wl-clipboard-rs}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store"
            "${pkgs.telegram-desktop}/bin/Telegram -startintray"
          ];
        };

        input = {
          keyboard = {
            layout = "us,eg";
            options = "grp:alt_shift_toggle";
            repeat_rate = 40;
            repeat_delay = 200;
            numlock_toggle = true;
          };
          mouse = {
            sensitivity = settings.common.mouse.sensitivity;
            accel_profile = settings.common.mouse.accelProfile;
            scroll_factor = settings.common.mouse.scrollSpeed;
            natural_scroll = settings.common.mouse.naturalScroll;
          };
          touchpad = {
            natural_scroll = settings.common.mouse.naturalScroll;
            disable_while_typing = true;
            gestures = {
              three_finger = {
                up = "workspaces";
                down = "workspaces";
                left = "workspaces";
                right = "workspaces";
              };
              four_finger = {
                up = "overview";
                down = "overview_spread";
              };
            };
          };
          focus.follows_mouse = "sloppy";
          cursor = {
            theme = settings.common.cursor.name;
            size = settings.common.cursor.size;
          };
        };

        layout = {
          mode = "dwindle";
          gap = 11;
        };

        appearance = {
          border_width = 4;
          corner_radius = settings.modules.desktop.hyprland.rounding;
          shadow.enabled = settings.modules.desktop.hyprland.shadow.enable;
          title_bar = {
            mode = "on";
            height = 33;
            font = "JetBrainsMono Nerd Font 13";
            title_align = "left";
            button_position = "left";
            buttons = [
              "close"
              "minimize"
              "maximize"
            ];
            button_size = 20;
            button_gap = 8;
            button_padding = 15;
            button_glyph = "hover";
            button_background = true;
            actions.double_click = "window-toggle-maximize";
          };
          blur = {
            enabled = settings.modules.desktop.hyprland.blur.enable;
            radius = 4;
            passes = 2;
          };
        };

        animation = {
          enabled = true;
          duration_ms = 220;
          curve = "easeout";
          windows_in = {
            style = "popin";
            scale = 0.8;
          };
          windows_out = {
            style = "popin";
            scale = 0.8;
          };
          workspaces.style = "slide";
          layers.enabled = false;
        };

        colors.title_bar = {
          close = "#FF5F57FF";
          minimize = "#FEBC2EFF";
          maximize = "#28C840FF";
        };

        output = {
          "HDMI-A-1" = {
            mode = "2560x1440@144";
            position = [
              0
              0
            ];
            scale = 1.0;
            vrr = "fullscreen";
            tearing = true;
            bit_depth = 8;
          };
          "DP-1" = {
            mode = "1920x1080@60";
            position = [
              2560
              0
            ];
            scale = 1.0;
            vrr = "disabled";
            bit_depth = 8;
          };
        };

        screenshot = {
          path = "~/Pictures/Screenshots/%Y-%m-%dT%H%M%S.png";
          save_to_file = true;
          copy_to_clipboard = true;
        };

        keybinds = {
          # Applications and Noctalia
          "Mod" = "spawn noctalia msg panel-toggle launcher";
          "Mod+A" = "spawn noctalia msg panel-toggle launcher";
          "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
          "Mod+W" = "spawn ${settings.modules.desktop.xdg.defaults.webBrowser}";
          "Mod+E" = "spawn luciole";
          "Mod+R" = "spawn ${pkgs.mission-center}/bin/missioncenter";
          "Mod+T" =
            "spawn ${settings.modules.terminals.default.terminal.package}/bin/${settings.modules.terminals.default.terminal.name}";
          "Mod+X" = "spawn ${pkgs.zed-editor}/bin/zeditor";
          "Mod+C" = "spawn code";
          "Mod+P" = "window-toggle-pinned";
          "Mod+S" = "spawn noctalia msg panel-toggle control-center";
          "Mod+L" = "spawn noctalia msg screen-lock";

          # Window management
          "Mod+Escape" = {
            action = "window-close";
            repeat = false;
          };
          "Mod+F" = "window-toggle-fullscreen";
          "Mod+Alt+F" = "window-toggle-floating";
          "Mod+M" = "window-toggle-maximize-to-edges";
          "Mod+Ctrl+F" = "window-toggle-maximize";
          "Mod+O" = "layout-toggle-split";
          "Mod+Tab" = "overview-toggle";
          "Alt+Tab" = "window-switcher-hold";
          "Alt+Shift+Tab" = "window-switcher-hold reverse";
          "Mod+Ctrl+W" = "window-center";
          "Mod+Ctrl+K" = {
            action = "window-kill";
            repeat = false;
          };
          "Mod+Ctrl+L" = "session-quit";
          "Mod+Ctrl+R" = "config-reload";
          "Mod+Ctrl+P" = "spawn ${pkgs.pavucontrol}/bin/pavucontrol";

          # Utilities
          "Mod+F1" = "spawn sudo toggleInternet";
          "Mod+F2" = "spawn run-gamemode";
          "Mod+F4" = "spawn noctalia msg panel-toggle session";
          "Mod+F5" = "spawn waydroid session stop && notify-send 'Waydroid Is Closed.'";
          "Mod+Shift+C" = "spawn ${pkgs.hyprpicker}/bin/hyprpicker -a";

          # Focus, move, and swap windows
          "Mod+Left" = "window-focus-left";
          "Mod+Down" = "window-focus-down";
          "Mod+Up" = "window-focus-up";
          "Mod+Right" = "window-focus-right";
          "Mod+Alt+Left" = "window-swap-left";
          "Mod+Alt+Down" = "window-swap-down";
          "Mod+Alt+Up" = "window-swap-up";
          "Mod+Alt+Right" = "window-swap-right";
          "Mod+Shift+Left" = "output-focus-left";
          "Mod+Shift+Down" = "output-focus-down";
          "Mod+Shift+Up" = "output-focus-up";
          "Mod+Shift+Right" = "output-focus-right";

          # Workspace navigation and moving windows
          "Mod+Ctrl+Right" = "workspace-next";
          "Mod+Ctrl+Left" = "workspace-previous";
          "Mod+Ctrl+Alt+Right" = "window-move-to-workspace-next";
          "Mod+Ctrl+Alt+Left" = "window-move-to-workspace-previous";
          "Mod+Alt+Tab" = "window-switcher-hold";
          "Mod+Alt+Shift+Tab" = "window-switcher-hold reverse";

          # Mouse actions and screenshots
          "Mod+MouseLeft" = "window-move-drag";
          "Mod+MouseRight" = "window-resize-drag";
          "Mod+MouseMiddle" = "window-close";
          "Mod+WheelUp" = "workspace-previous";
          "Mod+WheelDown" = "workspace-next";
          "Ctrl+Print" = {
            action = "screenshot-region --freeze-screen --annotate";
            repeat = false;
          };
          "Mod+Shift+S" = {
            action = "screenshot-region --freeze-screen --directory ~/Pictures/Area";
            repeat = false;
          };
          "Ctrl+Alt+Print" = {
            action = "screenshot-all";
            repeat = false;
          };
          "Print" = {
            action = "screenshot-output";
            repeat = false;
          };

          # Noctalia media and brightness controls
          "XF86AudioRaiseVolume" = {
            action = "spawn noctalia msg volume-up";
            allow_when_locked = true;
          };
          "XF86AudioLowerVolume" = {
            action = "spawn noctalia msg volume-down";
            allow_when_locked = true;
          };
          "XF86AudioMute" = {
            action = "spawn noctalia msg volume-mute";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86MonBrightnessUp" = {
            action = "spawn noctalia msg brightness-up";
            allow_when_locked = true;
          };
          "XF86MonBrightnessDown" = {
            action = "spawn noctalia msg brightness-down";
            allow_when_locked = true;
          };
        }
        // numberedBinds "Mod+" "workspace-switch"
        // numberedBinds "Mod+Alt+" "window-move-to-workspace"
        // numberedBinds "Mod+Shift+" "window-move-to-workspace-silent";

        window_rule = [
          {
            match.app_id = "^waydroid.*$";
            default_fullscreen = true;
            blur = false;
          }
          {
            match.title = "^(Waydroid)$";
            default_fullscreen = true;
            blur = false;
          }
          {
            match.app_id = "^obsidian$";
            corner_radius = 0;
          }
          {
            match.app_id = [
              "^steam_app_.*$"
              "^gjs$"
              "^it[.]mijorus[.]smile$"
            ];
            title_bar = "off";
          }
        ];

        layer_rule = [
          {
            match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$";
            blur = true;
            blur_ignore_alpha = 0.6;
            blur_optimized = false;
          }
        ];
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
    pkgs.hyprpicker
  ];
}
