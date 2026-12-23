# Dux shell's per-user files. Dux itself enabled in c/s/dux.nix
# anything not set here is imperatively set in the settings app, and saved
# in ~/.config/dms.
{ ... }:
let
  theme = import ../theme.nix;
  c = theme.colors;
  hex = name: "#${c.${name}}";
in
{
  # Tokyo Night. Set it once in the settings app.
  xdg.configFile."dms/themes/tokyoNightNix/theme.json".text = builtins.toJSON {
    id = "tokyoNightNix";
    name = "Tokyo Night (theme.nix)";
    version = "1.0.0";
    author = "nixos-config";
    description = "Generated from common/theme.nix";
    # These colour role names are Material 3
    # In light mode Dux falls back to these too.
    dark = {
      primary = hex "blue";
      primaryText = hex "bg";
      primaryContainer = hex "blue0";
      secondary = hex "magenta";
      surfaceTint = hex "blue";
      background = hex "black";
      backgroundText = hex "fg";
      surface = hex "black";
      surfaceText = hex "fg";
      surfaceVariant = hex "bg-hl";
      surfaceVariantText = hex "white";
      surfaceContainer = hex "bg";
      surfaceContainerHigh = hex "bg-hl";
      surfaceContainerHighest = hex "gutter";
      outline = hex "comment";
      error = hex "red";
      success = hex "green";
      warning = hex "yellow";
      info = hex "cyan";

    };
  };
}
