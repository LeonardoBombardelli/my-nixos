{ config, ... }:
{
  security.audit.enable = true;
  security.auditd.enable = true;

  security.audit.backlogLimit = 8192;

  security.audit.rules = [
    "-w /etc/passwd -p wa -k identity"
    "-w /etc/shadow -p wa -k identity"
    "-w /etc/group -p wa -k identity"
    "-w /etc/gshadow -p wa -k identity"
    "-w /etc/doas.conf -p wa -k doas_config"
    "-w ${config.users.users.${config.my.user}.home}/.ssh -p wa -k ssh_keys"
    "-w /etc/ssh -p wa -k ssh_keys"
  ];
}
