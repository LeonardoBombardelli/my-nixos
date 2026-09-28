{ pkgs, ... }:
{
  home.packages = with pkgs; [
    krita
    gimp
  ];

  xdg.desktopEntries.krita = {
    name = "Krita";
    exec = "env QT_QPA_PLATFORM=wayland ${pkgs.krita}/bin/krita %F";
    icon = "krita";
    categories = [
      "Graphics"
      "2DGraphics"
    ];
    terminal = false;
    mimeType = [
      "image/png"
      "image/jpeg"
      "image/tiff"
      "application/x-krita"
    ];
  };
}
