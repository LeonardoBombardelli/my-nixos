{
  config,
  pkgs,
  inputs,
  ...
}:
let
  niri = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri-stable;
in
{
  programs.swaylock.enable = true;

  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = config.my.idle.lockAfter;
        command = "${pkgs.swaylock}/bin/swaylock -f";
      }
      {
        timeout = config.my.idle.screenOffAfter;
        command = "${niri}/bin/niri msg action power-off-monitors";
        resumeCommand = "${niri}/bin/niri msg action power-on-monitors";
      }
      {
        timeout = config.my.idle.suspendAfter;
        command = "systemctl suspend";
      }
    ];
    events = {
      "before-sleep" = "${pkgs.swaylock}/bin/swaylock -f -c 000000";
    };
  };
}
