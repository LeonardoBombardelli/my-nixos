{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.my.laptop {
  home.packages = with pkgs; [
    poweralertd
  ];

  systemd.user.services.poweralertd = {
    Service.ExecStart = "${pkgs.poweralertd}/bin/poweralertd";
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
