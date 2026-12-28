# Root of Home Manager config - wired up in system/users.nix
# NixOS options are visible to every HM module below as osConfig.*
{ osConfig, config, ... }:
{
  imports = [
    ./apps
    ./cli
    ./desktop
    ./security
  ];

  # home.username and home.homeDirectory are filled in from users.users by
  # Home Manager's NixOS module. The state version follows the machine's.
  home.stateVersion = osConfig.system.stateVersion;
  home.sessionPath = [ "$HOME/.local/bin" ];

  # Greetd uses /bin/sh, not zsh, so put hm-session-vars.sh into .profile
  home.file.".profile".text = ''
    . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
  '';

  # chromium/electron apps - use wayland
  # home.sessionVariables reaches shells, and processes (inc compositors)
  # started from shells.
  # systemd.user.sessionVariables reaches programs started by systemd user units
  # including dux and anything it launches.
  home.sessionVariables.NIXOS_OZONE_WL = "1";
  systemd.user.sessionVariables.NIXOS_OZONE_WL = "1";

  # for gdb in emacs to work with libstdc++ pretty-printers from the nix store
  home.file.".gdbinit".text = ''
    add-auto-load-safe-path /nix/store
  '';

  # make fonts from home.packages visible to fontconfig
  fonts.fontconfig.enable = true;
}
