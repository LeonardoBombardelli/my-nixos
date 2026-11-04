{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gdu
    dust
    baobab
    nix-du
    graphviz
  ];
}
