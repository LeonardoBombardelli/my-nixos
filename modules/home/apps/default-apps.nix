{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nautilus
    gnome-text-editor
    evince
    playerctl

    obsidian
  ];

  home.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  };
}
