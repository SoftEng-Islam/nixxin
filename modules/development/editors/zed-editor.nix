{
  settings,
  lib,
  pkgs,
  ...
}:
let
  zedExtensions = [
    "opencode"
    "env"
    "git-firefly"
    "gleam"
    "graphql"
    "helm"
    "html"
    "just"
    "nix"
    "sql"
    "toml"
    "twig"
    "latex"
    "make"
    "scss"
    "csv"
    "ruff"
    "python-lsp"
    "kanso"
    "macos-classic"
    "material-icon-theme"
    "vue"
    "prisma"
    "ini"
  ];
in
{
  environment.systemPackages = with pkgs; [
    nil
    nixd
    zed-editor
    package-version-server
  ];
  home-manager.users.${settings.user.username} = {
    programs.zed-editor = {
      enable = true;
      package = pkgs.zed-editor;
      extraPackages = [ pkgs.nixd ];

      extensions = zedExtensions;
      userSettings = {
        # --- General ---
        auto_update = false;
        autosave = "off";
        base_keymap = "VSCode";
        cli_default_open_behavior = "existing_window";
        collaboration_panel.button = false;
        notification_panel.button = true;
        preview_tabs.enabled = true;
        session.trust_all_worktrees = true;
        telemetry = {
          diagnostics = false;
          metrics = false;
        };
        journal.hour_format = "hour24";

        # --- Editor (mirrors vscode.nix userSettings) ---
        auto_indent_on_paste = true;
        auto_signature_help = true;
        show_signature_help_after_edits = true;
        colorize_brackets = true;
        current_line_highlight = "all";
        cursor_animation.enabled = true;
        cursor_blink = true;
        cursor_shape = "bar";
        format_on_save = "on";
        hard_tabs = true;
        hide_mouse = "on_typing_and_action";
        hover_popover_delay = 350;
        hover_popover_enabled = true;
        inlay_hints.enabled = true;
        middle_click_paste = true;
        minimap.show = "never";
        mouse_wheel_zoom = true;
        preferred_line_length = 100;
        relative_line_numbers = "enabled";
        remove_trailing_whitespace_on_save = true;
        seed_search_query_from_cursor = "always";
        selection_highlight = true;
        show_completion_documentation = true;
        show_completions_on_input = true;
        show_edit_predictions = true;
        show_whitespaces = "boundary";
        show_wrap_guides = true;
        soft_wrap = "editor_width";
        sticky_scroll.enabled = false;
        tab_size = 4;
        use_auto_surround = true;
        use_autoclose = true;
        vim_mode = false;
        wrap_guides = [ 100 ];

        edit_predictions = {
          provider = "copilot";
          # github.copilot.nextEditSuggestions.enabled
          copilot.enable_next_edit_suggestions = true;
        };

        # --- Fonts ---
        # vscode: editor.fontFamily / fontSize 16 / lineHeight 25 / fontLigatures
        buffer_font_family = "CaskaydiaCove Nerd Font";
        buffer_font_fallbacks = [ "CaskaydiaCove Nerd Font" ];
        buffer_font_size = 16;
        buffer_font_weight = 400;
        buffer_line_height.custom = 1.5625;
        ui_font_family = "CaskaydiaCove Nerd Font";
        ui_font_size = 18;
        ui_font_weight = 400;

        # --- Languages ---
        languages = {
          # vscode "[python]": editor.insertSpaces = true
          Python = {
            hard_tabs = false;
            formatter = "language_server";
            format_on_save = "on";
          };

          Lua = {
            hard_tabs = false;
            tab_size = 2;
            formatter = "language_server";
            format_on_save = "on";
          };

          # vscode "[nix]": insertSpaces = true, tabSize = 2
          Nix = {
            hard_tabs = false;
            tab_size = 2;
            # Ensure you are using the LSP you prefer
            language_servers = [ "nixd" ];
            formatter.external = {
              command = "${pkgs.nixfmt}/bin/nixfmt";
              arguments = [ ];
            };
            format_on_save = "on";
          };

          # vscode "[markdown]": tabSize = 2, wordWrap = "bounded"
          Markdown = {
            hard_tabs = false;
            tab_size = 2;
            soft_wrap = "bounded";
          };

          # vscode: editor.defaultFormatter = "esbenp.prettier-vscode" for TS/JS
          TypeScript = {
            formatter = "prettier";
          };
          TSX = {
            formatter = "prettier";
          };
          JavaScript = {
            formatter = "prettier";
          };
          JSX = {
            formatter = "prettier";
          };

          # vscode "[vue]": editor.defaultFormatter = "Vue.volar"
          Vue = {
            formatter = "language_server";
          };
        };

        # --- LSP ---
        lsp.nil.initialization_options.formatting.command = [ "nixfmt" ];
        lsp.nixd.initialization_options = {
          nix = {
            flake = {
              # This suppresses the error by allowing nixd to fetch inputs automatically
              autoArchive = true;
            };
          };
        };
        # Vue language server: point it at the project's TypeScript SDK so it
        # initializes correctly (fixes cascading "( expected" ts-plugin errors
        # in .vue files under pnpm projects).
        lsp.vue.initialization_options.typescript.tsdk = "./node_modules/typescript/lib";
        lsp = {
          rust-analyzer = {
            initialization_options = {
              check = {
                command = "clippy"; # rust-analyzer.check.command (default: "check")
              };
              inlayHints = {
                maxLength = null;
                lifetimeElisionHints = {
                  enable = "skip_trivial";
                  useParameterNames = true;
                };
                closureReturnTypeHints = {
                  enable = "always";
                };
              };
            };
          };
        };

        # --- Git ---
        # vscode: git.autofetch = false, no inline blame
        git = {
          auto_fetch.enabled = false;
          inline_blame.enabled = false;
        };

        # --- File scanning (vscode files.watcherExclude / search.exclude) ---
        file_scan_exclusions = [
          "**/.ruff_cache"
          "**/__pycache__"
          "**/*.egg-info"
          "**/dist"
          "**/target"
          "**/node_modules"
          "**/.venv"
          "**/.next"
          "**/.nuxt"
          "**/.output"
          "**/.pre-commit-config.yaml"
          "**/.devenv.flake.nix"
          "**/.devenv"
          "**/.direnv"
          "**/.helix"
          "**/*.lock"
          "**/.envrc"
          # default values below
          "**/.git"
          "**/.svn"
          "**/.hg"
          "**/.jj"
          "**/.sl"
          "**/.repo"
          "**/CVS"
          "**/.DS_Store"
          "**/Thumbs.db"
          "**/.classpath"
          "**/.settings"
        ];

        # vscode files.associations
        file_types = {
          CSS = [ "*.css" ];
          JSONC = [
            "appsettings*.json"
            "**/.zed/*.json"
            "**/.zed/*.jsonc"
            "**/.vscode/**/*.json"
            "**/{zed,Zed}/{settings,keymap,tasks,debug}.json"
            "tsconfig*.json"
          ];
          Markdown = [
            ".rules"
            ".cursorrules"
            ".windsurfrules"
            ".clinerules"
          ];
          Env = [ ".env.*" ];
        };

        auto_install_extensions = lib.genAttrs zedExtensions (_: true);

        # --- Terminal (vscode terminal.integrated.*) ---
        terminal = {
          blinking = "on";
          copy_on_select = true;
          cursor_shape = "bar";
          font_family = "Fira Code";
          font_size = 14;
          font_weight = 700;
          max_scroll_history_lines = 5000;
        };

        # --- Gutter ---
        gutter = {
          breakpoints = true;
          code_actions = true;
          folds = true;
          line_numbers = true;
          runnables = true;
        };

        indent_guides = {
          active_line_width = 1;
          background_coloring = "disabled";
          coloring = "indent_aware"; # "fixed" or "indent_aware"
          enabled = true;
          line_width = 1;
        };

        # --- Scrollbar ---
        scrollbar = {
          axes = {
            horizontal = true;
            vertical = true;
          };
          cursors = true;
          diagnostics = "all";
          git_diff = true;
          search_results = true;
          selected_symbol = true;
          selected_text = true;
          show = "auto";
        };

        # --- Title Bar ---
        title_bar = {
          show_branch_icon = false;
          show_onboarding_banner = true;
          show_user_picture = true;
        };

        # --- Toolbar ---
        toolbar = {
          agent_review = false;
          breadcrumbs = true;
          quick_actions = true;
          selections_menu = true;
        };

        # --- Node (for extensions / language servers) ---
        node = {
          path = lib.getExe pkgs.nodejs;
          npm_path = lib.getExe' pkgs.nodejs "npm";
        };
      };
      userKeymaps = [
        {
          context = "Workspace";
          bindings = {
            ctrl-shift-t = "workspace::NewTerminal";
            ctrl-r = "projects::OpenRecent";
          };
        }
        {
          context = "Terminal";
          bindings = {
            ctrl-c = "terminal::Copy";
            ctrl-v = "terminal::Paste";
          };
        }
        {
          context = "Editor";
          bindings = {
            ctrl-shift-s = "editor::SortLinesCaseSensitive";
          };
        }
      ];
    };
  };
}
