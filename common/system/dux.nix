# Dux shell: bar, launcher, notifier, lock/idle timeout, wallpaper, polkit
# agent, volume & brightness, all in one process.
# Runs in sway (and later mango, but not in plasma).
# Per-user files in common/desktop/dux.nix, everything else set imperatively
# in Dux's own settings app, and saved in ~/.config/dms
{ ... }:
{
  programs.dux-shell = {
    enable = true;
    # the default is graphical-session.target, and would be reached by every
    # session, including plasma.
    systemd.target = "sway-session.target";
  };

  # Dux settings are in .config/dms/settings.json which we've left mutable
  # It also reads /etc/dms/cli-policy.json, which we'll declare.
  environment.etc."dms/cli-policy.json".text = builtins.toJSON {
    policy_version = 1;
    lock_settings = {
      lockBeforeSuspend = true;
      acLockTimeout = 600; # seconds
      batteryLockTimeout = 600;
    };
  };

  # battery level and charging state, for Dux's battery widget.
  services.upower.enable = true;
}
