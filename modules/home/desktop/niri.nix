{ config, lib, ... }:
{
  programs.niri.settings = {
    # niri-flake does not pick up Stylix's cursor on its own.
    cursor = lib.mkIf (config.stylix.cursor != null) {
      theme = config.stylix.cursor.name;
      size = config.stylix.cursor.size;
    };
    prefer-no-csd = true;
    input.keyboard.xkb = {
      layout = "br,us";
      # variant = "";
    };
    input.touchpad = {
      tap = true;
      natural-scroll = true;
      dwt = true;
    };
    input.focus-follows-mouse.enable = config.my.laptop;
    input.warp-mouse-to-focus.enable = true;

    screenshot.path = null;

    window-rules = [
      {
        geometry-corner-radius = 10.0;
        clip-to-geometry = true;
      }
      {
        matches = [
          { app-id = "^org\\.pulseaudio\\.pavucontrol$"; }
          { app-id = "blueman-manager"; }
          { app-id = "^nm-connection-editor$"; }
        ];
        open-floating = true;
      }
    ];

    layout = {
      gaps = 8;
      focus-ring = {
        width = 4;
        active.color = "#7fc8ff";
        inactive.color = "#505050";
      };
      preset-column-widths = [
        { proportion = 0.33333; }
        { proportion = 0.5; }
        { proportion = 0.66667; }
      ];
      default-column-width = {
        proportion = 0.5;
      };
      always-center-single-column = true;
      struts = {
        left = 16;
        right = 16;
      };
      tab-indicator = {
        hide-when-single-tab = true;
        place-within-column = true;
      };
    };

    binds = {
      "Mod+H".action.show-hotkey-overlay = { };
      "Mod+Space".action.switch-layout = "next";

      "Mod+T".action.spawn = "alacritty";
      "Mod+D".action.spawn = "fuzzel";
      "Super+Alt+L".action.spawn = "swaylock";

      "Mod+Q" = {
        repeat = false;
        action.close-window = { };
      };
      "Mod+O" = {
        repeat = false;
        action.toggle-overview = { };
      };

      "Mod+Left".action.focus-column-left = { };
      "Mod+Down".action.focus-window-down = { };
      "Mod+Up".action.focus-window-up = { };
      "Mod+Right".action.focus-column-right = { };

      "Mod+Shift+Left".action.move-column-left = { };
      "Mod+Shift+Down".action.move-window-down = { };
      "Mod+Shift+Up".action.move-window-up = { };
      "Mod+Shift+Right".action.move-column-right = { };

      "Mod+Home".action.focus-column-first = { };
      "Mod+End".action.focus-column-last = { };

      "Mod+Ctrl+Left".action.focus-monitor-left = { };
      "Mod+Ctrl+Down".action.focus-monitor-down = { };
      "Mod+Ctrl+Up".action.focus-monitor-up = { };
      "Mod+Ctrl+Right".action.focus-monitor-right = { };
      "Mod+Alt+Left".action.move-window-to-monitor-left = { };
      "Mod+Alt+Right".action.move-window-to-monitor-right = { };

      "Mod+Page_Down".action.focus-workspace-down = { };
      "Mod+Page_Up".action.focus-workspace-up = { };

      "Mod+Shift+Page_Down".action.move-column-to-workspace-down = { };
      "Mod+Shift+Page_Up".action.move-column-to-workspace-up = { };

      "Mod+Ctrl+Page_Down".action.move-workspace-down = { };
      "Mod+Ctrl+Page_Up".action.move-workspace-up = { };

      "Mod+BracketLeft".action.consume-or-expel-window-left = { };
      "Mod+BracketRight".action.consume-or-expel-window-right = { };

      "Mod+R".action.switch-preset-column-width = { };
      "Mod+Shift+R".action.switch-preset-column-width-back = { };

      "Mod+Ctrl+Shift+R".action.switch-preset-window-height = { };
      "Mod+Ctrl+R".action.reset-window-height = { };

      "Mod+F".action.maximize-column = { };
      "Mod+Shift+F".action.fullscreen-window = { };

      "Mod+Ctrl+F".action.expand-column-to-available-width = { };
      "Mod+C".action.center-column = { };
      "Mod+Ctrl+C".action.center-visible-columns = { };

      "Mod+Minus".action.set-column-width = "-10%";
      "Mod+Equal".action.set-column-width = "+10%";
      "Mod+Shift+Minus".action.set-window-height = "-10%";
      "Mod+Shift+Equal".action.set-window-height = "+10%";

      "Mod+V".action.toggle-window-floating = { };
      "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = { };

      "Mod+W".action.toggle-column-tabbed-display = { };

      "Print".action.screenshot = { };
      "Ctrl+Print".action.screenshot-screen = { };
      "Alt+Print".action.screenshot-window = { };

      "Mod+Shift+E".action.quit = { };
      "Ctrl+Alt+Delete".action.quit = { };
      "Mod+Shift+P".action.power-off-monitors = { };

      "Mod+Escape" = {
        allow-inhibiting = false;
        action.toggle-keyboard-shortcuts-inhibit = { };
      };

      "XF86AudioRaiseVolume" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0";
      };
      "XF86AudioLowerVolume" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-";
      };
      "XF86AudioMute" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };
      "XF86AudioPlay" = {
        allow-when-locked = true;
        action.spawn-sh = "playerctl play-pause";
      };
      "XF86AudioPrev" = {
        allow-when-locked = true;
        action.spawn-sh = "playerctl previous";
      };
      "XF86AudioNext" = {
        allow-when-locked = true;
        action.spawn-sh = "playerctl next";
      };
    };
  };
}
