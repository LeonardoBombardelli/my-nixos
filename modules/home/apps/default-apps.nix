{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nautilus
    gnome-text-editor
    evince
    playerctl
  ];

  home.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  };
}
