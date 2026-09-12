{ config, ... }:
{
  services.restic.backups.haruspex = {
    paths = [
      "/home/lbbombardelli"
    ];

    exclude = [
      "/home/lbbombardelli/.cache"
      "/home/lbbombardelli/.local/share/Trash"
      "/home/lbbombardelli/.npm"
      "/home/lbbombardelli/.cargo"
      "/home/lbbombardelli/.dotnet"
      "/home/lbbombardelli/.local/share/Steam"
    ];

    repositoryFile = config.age.secrets.restic-repository.path;
    passwordFile = config.age.secrets.restic-password.path;

    initialize = true;

    timerConfig = {
      OnCalendar = "04:00";
      RandomizedDelaySec = "30m";
      Persistent = true;
    };

    pruneOpts = [
      "--keep-daily=7"
      "--keep-weekly=4"
      "--keep-monthly=6"
      "--keep-yearly=3"
    ];

    user = "root";
  };
}
