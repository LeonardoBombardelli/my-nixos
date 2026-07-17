{ ... }:
{
  # niri-flake sets up most portals, but force the GTK file picker
  # (GNOME portal expects Nautilus and will fail without it)
  xdg.portal.config.niri = {
    "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
  };
}
