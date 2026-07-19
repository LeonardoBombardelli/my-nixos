{ config, pkgs, ... }:

let
  citySecrets = builtins.fromJSON (builtins.readFile ../../../secrets/location.json);

in
{
  programs.waybar = {
    enable = true;

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 30;
      spacing = 4;
      gtk-layer-shell = true;

      modules-left = [
        "niri/workspaces"
        "niri/window"
      ];
      modules-center = [ "clock" ];
      modules-right = [
        "cpu"
        "memory"
        "custom/weather"
        "pulseaudio"
        "network"
        "bluetooth"
        "battery"
        "tray"
        "custom/logout"
      ];

      "niri/workspaces" = {
        format = "{icon}";
        all-outputs = false;
        format-icons = {
          active = "<big>◉</big>";
          default = "<small>○</small>";
          focused = "●";
          urgent = "!";
          empty = "·";
        };
      };

      "niri/window" = {
        format = "{}";
        max-length = 36;
        rewrite = {
          "(.*)Mozilla Firefox(.*)" = "🌐 $1";
          "" = "";
        };
      };

      cpu = {
        interval = 3;
        format = "{usage}% ";
        format-alt = "{load} ";
        tooltip = true;
        tooltip-format = "CPU: {usage}%\nFreq: {avgFrequency} GHz\nLoad: {load}";
        on-click = "foot btm";
      };

      memory = {
        interval = 3;
        format = "{used:0.1f}/{total:0.1f}GB ";
        format-alt = "{percentage}% ";
        tooltip = true;
        tooltip-format = "Used: {used} GiB\nAvail: {avail} GiB\nTotal: {total} GiB\nSwap: {swapPercentage}%";
        on-click = "foot btm";
      };

      clock = {
        format = " {:%H:%M} ";
        format-alt = " {:%A, %B %d — %H:%M} ";
        tooltip-format = "<tt><small>{calendar}</small></tt>";
        calendar = {
          mode = "month";
          mode-mon-col = 3;
          weeks-pos = "left";
          on-scroll = 1;
          on-click-right = "mode";
          format = {
            months = "<span color='#${config.lib.stylix.colors.base06}'><b>{}</b></span>";
            days = "<span color='#${config.lib.stylix.colors.base0A}'><b>{}</b></span>";
            weeks = "<span color='#${config.lib.stylix.colors.base0B}'><b>W{}</b></span>";
            weekdays = "<span color='#${config.lib.stylix.colors.base0A}'><b>{}</b></span>";
            today = "<span color='#${config.lib.stylix.colors.base08}'><b><u>{}</u></b></span>";
          };
        };
        actions = {
          on-click-right = "mode";
          on-click-middle = "shift_reset";
          on-scroll-up = "shift_up";
          on-scroll-down = "shift_down";
        };
      };

      pulseaudio = {
        scroll-step = 5;
        format = " {icon} {volume}% ";
        format-muted = " 󰸈 Muted ";
        format-bluetooth = " {icon} {volume}% ";
        format-bluetooth-muted = " 󰸈 Muted  ";
        format-icons = {
          headphone = "♪";
          hands-free = "♪";
          headset = "♪";
          phone = "♪";
          default = [
            "🔈"
            "🔉"
            "🔊"
          ];
        };
        on-click = "pavucontrol";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        tooltip-format = "{volume}%";
      };

      network = {
        format-wifi = "  {essid} ";
        format-ethernet = "  Connected ";
        format-linked = " {ifname} (No IP) ";
        format-disconnected = "  Disconnected ";
        tooltip-format-wifi = "  {essid}\nIP: {ipaddr}\nStrength: {signalStrength}%";
        tooltip-format-ethernet = " {ifname}\nIP: {ipaddr}";
        format-alt = " {ifname}: {ipaddr} ";
        on-click = "nm-connection-editor";
      };

      bluetooth = {
        format = " ";
        format-alt = " ";
        format-connected = " {device_alias} ";
        format-connected-battery = " {device_alias} {device_battery_percentage}% ";
        tooltip-format = "{controller_alias}\n{num_connections} connected";
        tooltip-format-connected = "{controller_alias}\n{num_connections} connected\n{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias} — {device_address}";
        on-click-right = "blueman-manager";
      };

      battery = {
        states = {
          warning = 30;
          critical = 15;
        };
        format = " {icon} {capacity}% ";
        format-charging = " ⚡ {capacity}% ";
        format-plugged = "  {capacity}% ";
        format-alt = " {time} {icon} ";
        format-icons = [
          "󰁺"
          "󰁻"
          "󰁼"
          "󰁽"
          "󰁾"
          "󰁿"
          "󰂀"
          "󰂁"
          "󰂂"
          "󰁹"
        ];
        tooltip-format = "Charge: {capacity}%\nHealth: {health}%";
      };

      tray = {
        spacing = 8;
        icon-size = 16;
      };

      "custom/logout" = {
        format = "⏻";
        tooltip = false;
        on-click = "niri msg action quit";
      };

      "custom/weather" = {
        format = "{}";
        tooltip = true;
        interval = 3600;
        return-type = "json";
        exec = ''wttrbar --location "${citySecrets.city}" --custom-indicator "{ICON} {temp_C}°C"'';
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "JetBrains Mono Nerd Font", "Symbols Nerd Font", monospace;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background: alpha(@base00, 0.85);
        color: @base05;
      }

      /* ── Workspaces ── */
      #workspaces button {
        padding: 0 10px;
        color: @base03;
        background: transparent;
        border-radius: 0;
      }

      #workspaces button.focused {
        color: @base0D;
        font-weight: bold;
      }

      #workspaces button.active {
        color: @base0B;
      }

      #workspaces button.urgent {
        color: @base08;
      }

      #workspaces button.empty {
        color: @base01;
      }

      #workspaces button:hover {
        background: alpha(@base0D, 0.15);
        color: @base05;
      }

      /* ── Window title ── */
      #window {
        padding: 0 12px;
        color: @base06;
      }

      /* ── Clock ── */
      #clock {
        font-weight: bold;
        color: @base05;
        padding: 0 12px;
      }

      /* ── Hardware modules ── */
      #pulseaudio, #network, #bluetooth, #battery #memory #cpu #custom-weather {
        padding: 0 10px;
        color: @base05;
      }

      #pulseaudio {
        color: @base0A;
      }

      #network {
        color: @base0C;
      }

      #network.disconnected {
        color: @base08;
      }

      #bluetooth {
        color: @base0D;
      }

      /* ── Battery states ── */
      #battery {
        color: @base0B;
      }

      #battery.warning {
        color: @base0A;
      }

      #battery.critical {
        color: @base08;
        animation-name: blink;
        animation-duration: 1s;
        animation-timing-function: linear;
        animation-iteration-count: infinite;
        animation-direction: alternate;
      }

      #battery.charging {
        color: @base0B;
      }

      @keyframes blink {
        to { color: @base08; }
      }

      /* ── Tray ── */
      #tray {
        padding: 0 8px;
      }

      #tray > .passive {
        -gtk-icon-effect: dim;
      }

      #tray > .needs-attention {
        -gtk-icon-effect: highlight;
      }

      /* --- Weather button --- */

      #custom-weather {
        font-family: "JetBrains Mono Nerd Font";
        padding: 0 16px;
      }

      /* ── Logout button ── */
      #custom-logout {
        padding: 0 12px;
        color: @base08;
        font-size: 16px;
      }

      #custom-logout:hover {
        background: alpha(@base08, 0.15);
      }
    '';
  };

  programs.niri.settings = {
    spawn-at-startup = [
      { argv = [ "waybar" ]; }
    ];
  };

  home.packages = with pkgs; [
    pavucontrol
    networkmanagerapplet
    blueman
    wttrbar
  ];
}
