{ pkgs, ... }:
{
  users.groups.davfs2 = { };

  users.users.davfs2 = {
    isSystemUser = true;
    group = "davfs2";
  };

  users.users.lbbombardelli = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "network"
      "davfs2"
    ];
  };

  programs.zsh.enable = true;
}