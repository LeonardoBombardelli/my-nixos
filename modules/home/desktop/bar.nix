{
  config,
  osConfig,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  citySecrets = builtins.fromJSON (builtins.readFile "${inputs.private}/location.json");

  # Keeps wttrbar's current conditions plus one summary line per day, dropping the hourly rows.
  weather = pkgs.writeShellApplication {
    name = "waybar-weather";
    runtimeInputs = [
      pkgs.wttrbar
      pkgs.jq
    ];
    text = ''
      wttrbar --location "$1" --custom-indicator "{ICON} {temp_C}°C" --nerd --hide-conditions |
        jq -c '.tooltip |= (
          split("\n") as $l
          | ($l | index("")) as $i
          | ($l[0:$i] | map(select(startswith("Location:") | not))) as $current
          | [ range($i; $l | length) as $k
              | select($l[$k] | startswith("<b>"))
              | ($l[$k] | sub("</?b>"; ""; "g") | sub(", .*$"; "")) as $day
              | ($l[$k + 1] | sub(" \\S+ [0-9]+%$"; "")) as $summary
              | "<b>\($day)</b>: \($summary)" ] as $days
          | $current + [""] + $days | join("\n"))'
    '';
  };

  # Prints one JSON line every 3 s with a ▁…█ bar for network or disk throughput.
  # Throughput has no natural 100%, so the bar steps through roughly logarithmic thresholds.
  throughput = pkgs.writeShellApplication {
    name = "waybar-throughput";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gawk
    ];
    text = ''
      mode="$1"
      interval=3
      bars=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)

      if [[ "$mode" == net ]]; then
        icon="󰛳"
        labels=(Down Up)
        # 10 KB/s … 50 MB/s
        thresholds=(10000 100000 500000 1000000 5000000 10000000 50000000)
        # Virtual interfaces would count the same traffic twice (Tailscale rides on Wi-Fi).
        sample() {
          awk 'NR > 2 { sub(/:/, " "); if ($1 !~ /^(lo|tailscale|veth|podman|br-|docker|virbr)/) { a += $2; b += $10 } }
               END { printf "%d %d\n", a, b }' /proc/net/dev
        }
      else
        icon="󰋊"
        labels=(Read Write)
        # 100 KB/s … 1 GB/s
        thresholds=(100000 1000000 10000000 50000000 100000000 500000000 1000000000)
        # Whole disks only (partitions would double count); diskstats counts 512-byte sectors.
        sample() {
          awk '$3 ~ /^(nvme[0-9]+n[0-9]+|sd[a-z]+|mmcblk[0-9]+)$/ { a += $6 * 512; b += $10 * 512 }
               END { printf "%d %d\n", a, b }' /proc/diskstats
        }
      fi

      human() { numfmt --to=iec --suffix=B/s --format=%.1f "$1"; }

      emit() {
        local a=$1 b=$2 level=0 t
        for t in "''${thresholds[@]}"; do
          (( a + b >= t )) && level=$(( level + 1 ))
        done
        printf '{"text": "%s %s", "class": "level%d", "tooltip": "%s: %s\\n%s: %s"}\n' \
          "$icon" "''${bars[level]}" "$level" "''${labels[0]}" "$(human "$a")" "''${labels[1]}" "$(human "$b")"
      }

      emit 0 0
      read -r prev_a prev_b < <(sample)
      while sleep "$interval"; do
        read -r a b < <(sample)
        emit $(( (a - prev_a) / interval )) $(( (b - prev_b) / interval ))
        prev_a=$a
        prev_b=$b
      done
    '';
  };

  sunshineUrl = "https://localhost:47990";
  # Waybar refreshes the module when it receives SIGRTMIN+9 (see `signal` below).
  sunshineSignal = 9;

  sunshineStatus = pkgs.writeShellScript "waybar-sunshine-status" ''
    if systemctl --user is-active --quiet sunshine; then
      echo '{"text": "󰄙", "class": "on", "tooltip": "Sunshine on (right-click: ${sunshineUrl})"}'
    else
      echo '{"text": "󰞊", "class": "off", "tooltip": "Sunshine off"}'
    fi
  '';

  sunshineToggle = pkgs.writeShellScript "waybar-sunshine-toggle" ''
    if systemctl --user is-active --quiet sunshine; then
      systemctl --user stop sunshine
    else
      systemctl --user start sunshine
    fi
    systemctl --user kill --kill-whom=main --signal=SIGRTMIN+${toString sunshineSignal} waybar.service
  '';

in
{
  programs.waybar = {
    enable = true;
    systemd.enable = true;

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
        "niri/language"
        "custom/disk-io"
        "custom/net-throughput"
        "cpu"
        "memory"
        "custom/weather"
        "pulseaudio"
        "network"
      ]
      ++ lib.optional osConfig.hardware.bluetooth.enable "bluetooth"
      ++ lib.optional osConfig.services.sunshine.enable "custom/sunshine"
      ++ [
        "custom/notifications"
        "idle_inhibitor"
      ]
      ++ lib.optional config.my.laptop "battery"
      ++ [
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

      "niri/language" = {
        format = "󰌌 {short}";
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
        format = "󰘚 {icon}";
        format-icons = [
          "▁"
          "▂"
          "▃"
          "▄"
          "▅"
          "▆"
          "▇"
          "█"
        ];
        states = {
          warning = 70;
          critical = 90;
        };
        tooltip = true;
        tooltip-format = "CPU: {usage}%\nFreq: {avg_frequency} GHz\nLoad: {load}";
        on-click = "alacritty -e btm";
      };

      memory = {
        interval = 3;
        format = "󰍛 {icon}";
        format-icons = [
          "▁"
          "▂"
          "▃"
          "▄"
          "▅"
          "▆"
          "▇"
          "█"
        ];
        states = {
          warning = 70;
          critical = 90;
        };
        tooltip = true;
        tooltip-format = "Memory: {percentage}%\nUsed: {used} GiB\nAvail: {avail} GiB\nTotal: {total} GiB\nSwap: {swapPercentage}%";
        on-click = "alacritty -e btm";
      };

      "custom/net-throughput" = {
        exec = "${lib.getExe throughput} net";
        return-type = "json";
        on-click = "alacritty -e btm";
      };

      "custom/disk-io" = {
        exec = "${lib.getExe throughput} disk";
        return-type = "json";
        on-click = "alacritty -e btm";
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
        scroll-step = 10;
        format = "{icon} {volume}%";
        format-muted = "󰝟 Muted";
        format-bluetooth = "{icon} 󰂰 {volume}%";
        format-bluetooth-muted = "󰝟 󰂰 Muted";
        format-icons = {
          headphone = "󰋋";
          hands-free = "󰋎";
          headset = "󰋎";
          default = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
        };
        on-click = "pavucontrol";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        tooltip-format = "{volume}%";
      };

      network = {
        format-wifi = "{icon}";
        format-ethernet = "󰈀";
        format-linked = "󰤫";
        format-disconnected = "󰤮";
        format-icons = [
          "󰤯"
          "󰤟"
          "󰤢"
          "󰤥"
          "󰤨"
        ];
        tooltip-format-wifi = "{essid}\nIP: {ipaddr}\nStrength: {signalStrength}%";
        tooltip-format-ethernet = "{ifname}\nIP: {ipaddr}";
        tooltip-format-linked = "{ifname} (no IP)";
        tooltip-format-disconnected = "Disconnected";
        on-click = "nm-connection-editor";
      };

      bluetooth = {
        format-on = "󰂯";
        format-off = "󰂲";
        format-disabled = "󰂲";
        format-connected = "󰂱";
        format-connected-battery = "󰂱";
        tooltip-format = "{controller_alias}: {status}";
        tooltip-format-connected = "{controller_alias}\n{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}";
        tooltip-format-enumerate-connected-battery = "{device_alias} — {device_battery_percentage}%";
        on-click = "bluetoothctl show | grep -q 'Powered: yes' && bluetoothctl power off || bluetoothctl power on";
        on-click-right = "blueman-manager";
      };

      "custom/sunshine" = {
        exec = "${sunshineStatus}";
        return-type = "json";
        # Also polls, so starts/stops from the `sunshine-start`/`sunshine-stop` aliases show up.
        interval = 10;
        signal = sunshineSignal;
        on-click = "${sunshineToggle}";
        on-click-right = "xdg-open ${sunshineUrl}";
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          activated = "󰅶";
          deactivated = "󰾪";
        };
        tooltip-format-activated = "Staying awake: idle lock, screen-off and suspend paused";
        tooltip-format-deactivated = "Idle lock, screen-off and suspend active";
      };

      battery = {
        states = {
          warning = 30;
          critical = 15;
        };
        format = "{icon} {capacity}%";
        format-plugged = "󰚥 {capacity}%";
        format-icons = {
          default = [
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
          charging = [
            "󰢜"
            "󰂆"
            "󰂇"
            "󰂈"
            "󰢝"
            "󰂉"
            "󰢞"
            "󰂊"
            "󰂋"
            "󰂅"
          ];
        };
        tooltip-format = "Charge: {capacity}%\nHealth: {health}%";
        tooltip-format-charging = "Charge: {capacity}%\nFull in: {time}\nHealth: {health}%";
        tooltip-format-discharging = "Charge: {capacity}%\nEmpty in: {time}\nHealth: {health}%";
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
        exec = "${pkgs.lib.getExe weather} ${pkgs.lib.escapeShellArg citySecrets.city}";
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "${config.stylix.fonts.monospace.name}", monospace;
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
      #language, #pulseaudio, #network, #bluetooth, #idle_inhibitor, #battery, #memory, #cpu, #custom-weather, #custom-sunshine, #custom-net-throughput, #custom-disk-io {
        padding: 0 10px;
        color: @base05;
      }

      #cpu.warning, #memory.warning, #custom-net-throughput.level6, #custom-disk-io.level6 {
        color: @base0A;
      }

      #cpu.critical, #memory.critical, #custom-net-throughput.level7, #custom-disk-io.level7 {
        color: @base08;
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

      #idle_inhibitor.deactivated {
        color: @base03;
      }

      #idle_inhibitor.activated {
        color: @base0A;
      }

      #bluetooth {
        color: @base0D;
      }

      #bluetooth.off, #bluetooth.disabled {
        color: @base03;
      }

      #custom-sunshine.off {
        color: @base03;
      }

      #custom-sunshine.on {
        color: @base0B;
      }

      #bluetooth.connected {
        color: @base0B;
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
        font-family: "${config.stylix.fonts.monospace.name}";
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

  home.packages = [
    pkgs.pavucontrol
    pkgs.networkmanagerapplet
  ]
  ++ lib.optional osConfig.hardware.bluetooth.enable pkgs.blueman
  ++ [ pkgs.wttrbar ];
}
