# Per-user plasma settings

# Plasma writes its settings in ~/.config files, but if the files are rewritten,
# HM panics rather than overwriting with its version - unless we force it.
{ osConfig, lib, ... }:
let
  inherit (osConfig.services.xserver) xkb;
  theme = import ../theme.nix;
  c = theme.colors;

  # split rrggbb into dec,dec,dec for kde.
  rgb =
    name:
    let
      byte = i: toString (lib.fromHexString (builtins.substring i 2 c.${name}));
    in
    "${byte 0},${byte 2},${byte 4}";
  colourSet = bg: bgAlt: fg: {
    BackgroundNormal = rgb bg;
    BackgroundAlternate = rgb bgAlt;
    ForegroundNormal = rgb fg;
    ForegroundInactive = rgb "comment";
    ForegroundActive = rgb "cyan";
    ForegroundLink = rgb "blue";
    ForegroundVisited = rgb "magenta";
    ForegroundNegative = rgb "red";
    ForegroundNeutral = rgb "yellow";
    ForegroundPositive = rgb "green";
    DecorationFocus = rgb "blue";
    DecorationHover = rgb "cyan";
  };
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

    xdg.dataFile."color-schemes/TokyoNightNix.colors".text = lib.generators.toINI { } {
      General = {
        Name = "Tokyo Night (theme.nix)";
        ColorScheme = "TokyoNightNix";
      };
      "Colors:Window" = colourSet "black" "bg" "fg";
      "Colors:View" = colourSet "bg" "black" "fg";
      "Colors:Button" = colourSet "bg-hl" "gutter" "fg";
      "Colors:Selection" = colourSet "blue0" "blue0" "fg";
      "Colors:Tooltip" = colourSet "black" "bg" "fg";
      "Colors:Complementary" = colourSet "black" "bg" "fg";
      "Colors:Header" = colourSet "black" "bg" "fg";
      WM = {
        activeBackground = rgb "black";
        activeForeground = rgb "fg";
        activeBlend = rgb "blue";
        inactiveBackground = rgb "black";
        inactiveForeground = rgb "comment";
        inactiveBlend = rgb "comment";
      };
    };
  };
}
