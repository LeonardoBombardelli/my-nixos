{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nautilus
    gnome-text-editor
    evince
    playerctl

    obsidian
    zathura
    davfs2
    zotero
  ];

  home.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  };

  xdg.mimeApps.defaultApplications = {
    "application/pdf" = [ "zathura.desktop" ];
    "application/x-pdf" = [ "zathura.desktop" ];

    "x-scheme-handler/http" = [ "firefox.desktop" ];
    "x-scheme-handler/https" = [ "firefox.desktop" ];
    "text/html" = [ "firefox.desktop" ];

    "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
  };
}
