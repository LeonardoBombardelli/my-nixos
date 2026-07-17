{ pkgs, ... }:
{
  users.users.lbbombardelli = {
    isNormalUser = true;
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;
}
