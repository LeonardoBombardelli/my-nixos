{ pkgs, ... }:
{
  programs.swaylock.enable = true;

  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.swaylock}/bin/swaylock -f";
      }
      {
        timeout = 600;
        command = "systemctl suspend";
      }
    ];
    events = {
      "before-sleep" = "${pkgs.swaylock}/bin/swaylock -f";
    };
  };

  programs.niri.settings = {
    spawn-at-startup = [
      { argv = [ "swayidle" ]; }
    ];
  };

  home.packages = with pkgs; [
    fprintd
  ];
}
