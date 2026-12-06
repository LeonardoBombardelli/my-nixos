{ config, lib, inputs, ... }:
let
  user = config.my.user;
  home = config.users.users.${user}.home;

  devicesFile = "${inputs.private}/syncthing.json";
  devices = lib.optionalAttrs (builtins.pathExists devicesFile) (
    builtins.fromJSON (builtins.readFile devicesFile)
  );

  folder = name: {
    path = "${home}/${name}";
    devices = builtins.attrNames devices;
    versioning = {
      type = "trashcan";
      params.cleanoutDays = "14";
    };
  };
in
{
  services.syncthing = {
    enable = true;
    inherit user;
    group = config.users.users.${user}.group;
    dataDir = home;
    openDefaultPorts = false;

    settings = {
      options = {
        globalAnnounceEnabled = false;
        localAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
        urAccepted = -1;
        crashReportingEnabled = false;
      };

      devices = lib.mapAttrs (_: d: {
        inherit (d) id;
        addresses = [ "tcp://${d.address}:22000" ];
      }) devices;

      folders = {
        documents = folder "Documents" // {
          ignorePatterns = [
            "(?d).devenv"
            "(?d).direnv"
            "(?d).venv"
            "(?d)node_modules"
            "(?d)__pycache__"
            "(?d)__marimo__"
            "(?d).ruff_cache"
          ];
        };
        pictures = folder "Pictures";
        music = folder "Music";
        videos = folder "Videos";
        nixos-private = folder "nixos-private" // {
          versioning = null;
        };
      };
    };
  };

  systemd.services.syncthing.environment.STNODEFAULTFOLDER = "1";
}
