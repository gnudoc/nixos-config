{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  ssh-add = lib.getExe' config.services.ssh-agent.package "ssh-add";
  askpass = "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";
in
{
  home.packages = [ pkgs.cloudflared ];

  # Create ~/.ssh/sockets dir for girion
  systemd.user.tmpfiles.rules = [
    "d %h/.ssh/sockets 0700 - - - -"
  ];
  services.ssh-agent.enable = true;
  # The above means the ssh socket is made so the emacs daemon can grab
  # the SSH_AUTH_SOCK (see emacs.nix). This and ssh-add.service below
  # mean smooth git commits and pushes

  # A graphical passphrase prompt for ssh, ssh-add and ssh-keygen when
  # they have no terminal to ask on - in Emacs, or started by systemd
  home.sessionVariables.SSH_ASKPASS = askpass;
  systemd.user.sessionVariables.SSH_ASKPASS = askpass;

  # Add the key to the agent once per graphical login, so that git's
  # signing (ssh-keygen -Y sign, from magit) finds it there and doesn't
  # need the passphrase. ExecCondition skips this when the agent already
  # holds a key: `ssh-add -l` succeeds, so `! ssh-add -l` exits 1, and an
  # ExecCondition exiting 1 skips the unit instead of failing it.
  systemd.user.services.ssh-add = {
    Unit = {
      Description = "Add the ssh key to ssh-agent";
      Requires = [ "ssh-agent.service" ];
      After = [
        "ssh-agent.service"
        "graphical-session.target"
      ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "oneshot";
      Environment = [
        "SSH_AUTH_SOCK=%t/${config.services.ssh-agent.socket}"
        "SSH_ASKPASS=${askpass}"
        "SSH_ASKPASS_REQUIRE=force"
      ];
      ExecCondition = "${pkgs.runtimeShell} -c '! ${ssh-add} -l >/dev/null'";
      ExecStart = "${ssh-add} %h/.ssh/id_ed25519";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # Host entries for my own machines live in an agenix secret (declared in
    # system/security.nix) so that this public repo doesn't describe the network.
    includes = [ osConfig.age.secrets.ssh_config.path ];
    settings = {
      "*" = {
        ServerAliveInterval = 30;
        ServerAliveCountMax = 3;
        AddKeysToAgent = "yes";
      };
      "github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = true;
      };
    };
  };
}
