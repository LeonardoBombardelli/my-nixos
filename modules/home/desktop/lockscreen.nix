{ pkgs, inputs, ... }:
let
  niri = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri-stable;
in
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
        timeout = 360;
        command = "${niri}/bin/niri msg action power-off-monitors";
        resumeCommand = "${niri}/bin/niri msg action power-on-monitors";
      }
      {
        timeout = 1800;
        command = "systemctl suspend";
      }
    ];
    events = {
      "before-sleep" = "${pkgs.swaylock}/bin/swaylock -f -c 000000";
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