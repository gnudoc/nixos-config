# greetd runs tuigreet on tty1. It lists the session files of the
# compositors enabled in this config and starts one.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Enabled compositors put .desktop files here using
  # services.displayManager.sessionPackages
  sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
in
{
  # The kernel prints its messages on the tty in front, which at boot is
  # the greeter's. Print only crit, alert and emerg there; the rest still
  # reaches the journal (journalctl -k -p err).
  boot.consoleLogLevel = 3;

  services.greetd = {
    enable = true;
    # Clear tty1 when greetd starts, and send its errors to the journal
    useTextGreeter = true;
    settings.default_session.command = lib.escapeShellArgs [
      (lib.getExe pkgs.tuigreet)
      "--time"
      "--asterisks"
      "--remember" # the last user
      "--remember-user-session"
      "--sessions"
      sessions
      "--theme"
      (lib.concatStringsSep ";" [
        "border=cyan"
        "title=lightcyan"
        "text=gray"
        "greet=white"
        "time=gray"
        "prompt=lightcyan"
        "input=white"
        "action=gray"
        "button=lightyellow"
      ])
    ];
  };
}
