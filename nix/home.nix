# Shared Umbriel + Noctalia settings for our penumbra machines. Import it next
# to penumbra's homeModules.default; it does nothing unless penumbra is
# enabled. Each machine adds its own on top through programs.umbriel.settings
# and programs.noctalia.settings; every bind and most values here are
# mkDefault so they can be replaced one at a time.
#
# Keys penumbra renders are deliberately absent: Umbriel applies its main
# config.toml last, so anything set here would beat them. Rendered:
#   Umbriel   appearance.*, colors.*, animation.*, effects.*  (the machine's
#             frame, programs.penumbra.frame)
#   Noctalia  theme palette/mode, wallpaper.default, shell.font_family, and
#             the look of the bars and dock  (palettes/, bars/, fonts/)
# Each machine sets its own window layout (tiling/scrolling/floating), its
# bars' widgets and position, the dock's behaviour, and its desktop widgets
# (Noctalia's edit mode); none of these come from here or from a theme.
{
  config,
  lib,
  ...
}:
let
  cfg = config.brittfred;
  inherit (lib) mkDefault;

  # This repo as penumbra sees it at runtime: a clone, or a working copy.
  themesDir = toString config.programs.penumbra.sources.brittfred.path;

  noctalia = cmd: "spawn noctalia msg ${cmd}";
  bind = action: mkDefault action;
  once =
    action:
    mkDefault {
      inherit action;
      repeat = false;
    };
  locked =
    action:
    mkDefault {
      inherit action;
      allow_when_locked = true;
    };
in
{
  options.brittfred.terminal = lib.mkOption {
    type = lib.types.str;
    default = "ghostty";
    description = "Command for Mod+Return.";
  };

  config = lib.mkIf config.programs.penumbra.enable {
    programs.penumbra = {
      sources.brittfred.url = mkDefault "https://github.com/alfredricker/brittfred-themes.git";
      defaultTheme = mkDefault "noctalia";
    };

    programs.umbriel.settings = {
      input.keyboard.numlock_toggle = mkDefault true;

      layout.gap = mkDefault 8;

      keybinds = {
        "Mod+Return" = once "spawn ${cfg.terminal}";
        "Mod+E" = bind "spawn luciole";

        # Noctalia
        "Mod+Space" = bind (noctalia "panel-toggle launcher");
        "Mod+S" = bind (noctalia "panel-toggle control-center");
        "Mod+Comma" = bind (noctalia "settings-toggle");
        "Mod+Shift+W" = bind (noctalia "panel-toggle wallpaper");
        "Mod+Shift+T" = bind (noctalia "panel-toggle penumbra/picker:panel"); # theme picker
        "Mod+Shift+Space" = bind (noctalia "bar-toggle");
        "Mod+Shift+X" = bind (noctalia "notification-clear-active");
        "Mod+Escape" = bind (noctalia "session lock");
        "Mod+Shift+D" = bind (noctalia "desktop-widgets-toggle-edit");

        # Windows
        "Mod+W" = once "window-close";
        "Mod+Q" = once "window-close";
        "Mod+F" = once "window-toggle-maximize";
        "Mod+Shift+F" = once "window-toggle-fullscreen";
        "Mod+V" = once "window-toggle-floating";
        "Mod+Tab" = once "overview-toggle";
        "Mod+Shift+E" = bind "session-quit";
        "Mod+Left" = bind "window-focus-left";
        "Mod+Right" = bind "window-focus-right";
        "Mod+Up" = bind "window-focus-up";
        "Mod+Down" = bind "window-focus-down";
        "Mod+Shift+Left" = bind "window-move-left";
        "Mod+Shift+Right" = bind "window-move-right";
        "Mod+Shift+Up" = bind "window-move-up";
        "Mod+Shift+Down" = bind "window-move-down";
        "Mod+R" = once "layout-toggle-split";

        # Media keys through Noctalia so its on-screen display shows
        "XF86AudioRaiseVolume" = locked (noctalia "volume-up 2");
        "XF86AudioLowerVolume" = locked (noctalia "volume-down 2");
        "XF86AudioMute" = locked (noctalia "volume-mute");
        "XF86AudioPlay" = locked (noctalia "media toggle");
        "XF86AudioNext" = locked (noctalia "media next");
        "XF86AudioPrev" = locked (noctalia "media previous");
        "XF86MonBrightnessUp" = locked (noctalia "brightness-up 5");
        "XF86MonBrightnessDown" = locked (noctalia "brightness-down 5");
      }
      # Mod+1..9 switch workspace, Mod+Shift+1..9 send the window there
      // lib.listToAttrs (
        lib.concatMap (n: [
          (lib.nameValuePair "Mod+${toString n}" (bind "workspace-switch --index ${toString n}"))
          (lib.nameValuePair "Mod+Shift+${toString n}" (
            bind "window-move-to-workspace --index ${toString n}"
          ))
        ]) (lib.range 1 9)
      );

      window_rule = [
        {
          match.app_id = "^dev.noctalia.Noctalia$"; # settings window
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
        }
        {
          match.app_id = "^dev.noctalia.UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = {
            width = 800;
            height = 600;
          };
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_position = {
            x = 20;
            y = 20;
            anchor = "bottom_right";
          };
        }
      ];

      # Blur behind Noctalia's bars, panels, dock and desktop widgets (it
      # only shows when the frame turns blur on). Desktop widgets blur from
      # a lower alpha so the glass widgets (widgets/) frost what's behind.
      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
          blur = true;
          blur_ignore_alpha = 0.4;
          blur_popups = true;
        }
        {
          match.namespace = "^noctalia-desktop-widget-.*$";
          blur = true;
          blur_ignore_alpha = 0.1;
        }
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
          blur_optimized = false;
        }
      ];
    };

    programs.noctalia.settings = {
      shell = {
        telemetry_enabled = mkDefault false;
        polkit_agent = mkDefault true;
      };
      weather.enabled = mkDefault true;
      wallpaper.fill_mode = mkDefault "crop";

      # Real red/green/yellow/... in wallpaper palettes too (nudged toward the
      # primary colour), so the templates below can use them as accents.
      theme.terminal_colors = mkDefault "standard";

      # More colour in apps, on top of Noctalia's built-in templates. The
      # files are in templates/ and read from penumbra's copy of this repo,
      # so editing them applies on `penumbra refresh`, with no rebuild.
      theme.templates.user = {
        brittfred_gtk3 = {
          input_path = "${themesDir}/templates/gtk3.css";
          output_path = "$XDG_CONFIG_HOME/gtk-3.0/brittfred.css";
        };
        brittfred_gtk4 = {
          input_path = "${themesDir}/templates/gtk4.css";
          output_path = "$XDG_CONFIG_HOME/gtk-4.0/brittfred.css";
        };
      };
    };

    # Load our colours after Noctalia's. (Noctalia's GTK hook leaves gtk.css
    # alone as long as it imports noctalia.css.)
    xdg.configFile = lib.genAttrs [ "gtk-3.0/gtk.css" "gtk-4.0/gtk.css" ] (_: {
      force = true;
      text = ''
        @import url("noctalia.css");
        @import url("brittfred.css");
      '';
    });
  };
}
