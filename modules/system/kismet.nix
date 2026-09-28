{ config, lib, ... }:
{
  services.kismet = {
    enable = true;
    httpd.enable = true;
    settings.source.hci0 = {
      name = "bluetooth";
    };
  };

  # On demand only: `kismet-start`, then http://127.0.0.1:2501.
  systemd.services.kismet.wantedBy = lib.mkForce [ ];

  environment.shellAliases = {
    kismet-start = "doas systemctl start kismet && echo 'Kismet web UI: http://${config.services.kismet.httpd.address}:${toString config.services.kismet.httpd.port}'";
    kismet-stop = "doas systemctl stop kismet";
  };
}
