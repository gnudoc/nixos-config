# sets up mango on any host that sets my.desktop.mango.enable
# The config is in common/desktop/mango.nix
{ config, lib, ... }:
{
  # creates the my.desktop.mango.enable boolean option, with default false
  options.my.desktop.mango.enable = lib.mkEnableOption "the mango ssession";

  # mkIf is the right conditional to use
  # if..then..else would try to read the config while defining it.
  config = lib.mkIf config.my.desktop.mango.enable {
    # main package, session file, portal routing
    programs.mango.enable = true;
    # systemd unit file:
    systemd.packages = [ config.programs.mango.package ];
    # Make Dux "wantedBy" mango session
    systemd.user.services.dms.wantedBy = [ "mango-session.target" ];
  };
}
