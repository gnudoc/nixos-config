{ pkgs, ... }:

{
  gtk = {
    enable = true;
    # Plasma's gtk sync can replace the files below with its own, causing
    # HM to panic fail instead of clobbering. So force overwrite if needed.
    gtk2.force = true;
    gtk4.theme = null;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    font = {
      name = "Noto Sans";
      size = 10;
    };
  };
  xdg.configFile."gtk-3.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/settings.ini".force = true;

  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
    x11.enable = true; # in case we need an xwayland application
  };
}
