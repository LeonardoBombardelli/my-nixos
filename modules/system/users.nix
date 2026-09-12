{ pkgs, ... }:
{
  users.users.lbbombardelli = {
    isNormalUser = true;
    description = "Leonardo Bombardelli";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "davfs2"
    ];
  };

  programs.zsh.enable = true;

  services.davfs2.enable = true;
}
