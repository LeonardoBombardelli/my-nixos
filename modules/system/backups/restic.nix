{ ... }:
{
  services.restic.backups.haruspex = {
    paths = [
      "/home/lbbombardelli"
      "/home/lbbombardelli/nixos/secrets"
    ];

    exclude = [
      "/home/lbbombardelli/nixos/.git"
      "/home/lbbombardelli/nixos/secrets/restic-repository"
      "/home/lbbombardelli/nixos/secrets/restic-password"
      "/home/lbbombardelli/.cache"
      "/home/lbbombardelli/.local/share/Trash"
      "/home/lbbombardelli/.npm"
      "/home/lbbombardelli/.cargo"
      "/home/lbbombardelli/.dotnet"
      "/home/lbbombardelli/.local/share/Steam"
    ];

    repositoryFile = toString ../../secrets/restic-repository;
    passwordFile = toString ../../secrets/restic-password;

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
