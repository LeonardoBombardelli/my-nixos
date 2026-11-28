{
  config,
  inputs,
  ...
}:
let
  storageBox = (builtins.fromJSON (builtins.readFile "${inputs.private}/ssh.json")).storageBox;
in
{
  # Repository (agenix `restic-repository`): sftp:storagebox:/home/restic, shared by all hosts.
  # Root's key: /root/.ssh/storagebox (created by hand, public half added in the Hetzner Console).
  programs.ssh.extraConfig = ''
    Host storagebox
      HostName ${storageBox.hostname}
      User ${storageBox.user}
      Port ${toString storageBox.port}
      IdentityFile /root/.ssh/storagebox
      IdentitiesOnly yes
  '';

  programs.ssh.knownHosts.storagebox = {
    hostNames = [ "[${storageBox.hostname}]:${toString storageBox.port}" ];
    publicKey = storageBox.hostKey;
  };

  services.restic.backups.user-data = {
    paths = [
      "/home/lbbombardelli/Documents"
      "/home/lbbombardelli/Pictures"
      "/home/lbbombardelli/Zotero"
      "/home/lbbombardelli/nixos"
      "/home/lbbombardelli/nixos-private"
    ];

    exclude = [
      ".devenv"
      ".direnv"
      ".venv"
      "node_modules"
      "__pycache__"
      "__marimo__"
      ".ruff_cache"
    ];

    extraBackupArgs = [ "--exclude-caches" ];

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
      "--keep-monthly=12"
    ];

    user = "root";
  };

  environment.shellAliases = {
    backup-now = "doas systemctl start --no-block restic-backups-user-data.service && journalctl -u restic-backups-user-data.service -f --since now";
    backup-list = "doas restic-user-data snapshots";
  };

  systemd.services.restic-backups-user-data = {
    startLimitIntervalSec = 3600;
    startLimitBurst = 4;
    onFailure = [ "restic-failure-notify.service" ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "5min";
    };
  };
}
