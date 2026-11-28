{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.my.laptop {
  home.packages = with pkgs; [
    brightnessctl
  ];

  programs.niri.settings.binds = {
    "XF86MonBrightnessUp" = {
      allow-when-locked = true;
      action.spawn = [
        "brightnessctl"
        "set"
        "5%+"
      ];
    };
    "XF86MonBrightnessDown" = {
      allow-when-locked = true;
      action.spawn = [
        "brightnessctl"
        "set"
        "5%-"
      ];
    };
  };
}
