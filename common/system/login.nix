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
  services.greetd = {
    enable = true;
    # suppress the boot/kernel messages printing on the greeter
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
