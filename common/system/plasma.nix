# Plasma 6 as a third session, on hosts that set my.desktop.plasma.enable
# Its per-user files are in common/desktop/plasma.nix. everything else in
# System Settings.
{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.my.desktop.plasma.enable = lib.mkEnableOption "KDE Plasma session";

  config = lib.mkIf config.my.desktop.plasma.enable {
    services.desktopManager.plasma6.enable = true;
    environment.plasma6.excludePackages = [
      pkgs.kdePackages.elisa
      pkgs.kdePackages.konsole
      pkgs.kdePackages.khelpcenter
    ];
    programs.kde-pim.enable = false;
    services.orca.enable = false;
  };
}
