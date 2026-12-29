# Per-user plasma settings

# Plasma writes its settings in ~/.config files, but if the files are rewritten,
# HM panics rather than overwriting with its version - unless we force it.
{ osConfig, lib, ... }:
let
  inherit (osConfig.services.xserver) xkb;
in
{
  config = lib.mkIf osConfig.my.desktop.plasma.enable {
    xdg.configFile."kxkbrc" = {
      force = true;
      text = lib.generators.toINI { } {
        Layout = {
          Use = true;
          LayoutList = xkb.layout;
          VariantList = xkb.variant;
          Options = xkb.options;
          ResetOldOptions = true;
        };
      };
    };
    # Plasma's kded6rc file overwrites the gtk config files - prevent
    xdg.configFile."kded6rc" = {
      force = true;
      text = lib.generators.toINI { } {
        Module-gtkconfig.autoload = false;
      };
    };
  };
}
