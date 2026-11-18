{ pkgs, lib, ... }:
let
  # Waybar refreshes the module when it receives SIGRTMIN+8 (see `signal` below).
  waybarSignal = 8;

  dndStatus = pkgs.writeShellScript "waybar-dnd-status" ''
    if makoctl mode | grep -qx do-not-disturb; then
      echo '{"text": "󰂛", "class": "dnd", "tooltip": "Do not disturb"}'
    else
      echo '{"text": "󰂚", "class": "on", "tooltip": "Notifications on"}'
    fi
  '';
in
{
  services.mako = {
    enable = true;
    settings = {
      default-timeout = 3000;
      ignore-timeout = false;
      history = true;
      max-history = 4;
      sort = "-time";

      "mode=do-not-disturb" = {
        invisible = true;
      };
      "mode=do-not-disturb urgency=critical" = {
        invisible = false;
      };
    };
  };

  programs.waybar = {
    settings.mainBar."custom/notifications" = {
      exec = "${dndStatus}";
      return-type = "json";
      interval = "once";
      signal = waybarSignal;
      on-click = "makoctl mode -t do-not-disturb && systemctl --user kill --kill-whom=main --signal=SIGRTMIN+${toString waybarSignal} waybar.service";
    };

    style = lib.mkAfter ''
      #custom-notifications {
        padding: 0 10px;
        color: @base03;
      }

      #custom-notifications.dnd {
        color: @base0A;
      }
    '';
  };
}
