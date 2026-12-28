# mango config - on hosts with my.desktop.mango.enable. The compositor is
# set up in common/system/mango.nix (along with dux). The keybinds are dux's
# from dms/binds.conf along with the ones below.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = import ../theme.nix;
  c = theme.colors;
  inherit (osConfig.services.xserver) xkb;
  mango = osConfig.programs.mango.package;

  # reformat colours for mango: 0xRRGGBBAA
  color = name: "0x${c.${name}}ff";

  # A binding in the "emacs" key mode: back to the default mode, then the
  # command. mango splits a binding at commas and joins the command's parts
  # back up, so the comma in the mmsg command survives.
  emacsKey =
    key: command: "bind=NONE,${key},spawn_shell,mmsg dispatch setkeymode,default; exec ${command}";

  configText = ''
    # Keyboard from services.xserver.xkb
    xkb_rules_layout=${xkb.layout}
    xkb_rules_variant=${xkb.variant}
    xkb_rules_options=${xkb.options}

    # Touchpad (most of our prefs on sway are default on mango)
    trackpad_middle_button_emulation=1

    # Replicate our sway look. Dux's layout.conf, sourced below, can override
    # the gaps and border width from its settings app.
    # border_px=2
    # gap_inner_horizontal=2
    # gap_inner_vertical=2
    # gap_outer_horizontal=5
    # gap_outer_vertical=5
    # focus_color=${color "cyan"}
    # border_color=${color "br-black"}
    # urgent_color=${color "red"}
    # root_color=${color "bg"}
    # focused_opacity=0.95
    # unfocused_opacity=0.95
    # window_rule=focused_opacity:0.99,unfocused_opacity:0.99,app_id:chromium.*

    bind=SUPER,b,spawn,chromium

    # Super+e, then one key: an Emacs frame, as in sway.nix
    bind=SUPER,e,setkeymode,emacs
    key_mode=emacs
    ${emacsKey "e" "emacs-scratch"}
    ${emacsKey "d" "emacs-dired"}
    ${emacsKey "g" "emacs-magit"}
    ${emacsKey "t" "emacs-term"}
    ${emacsKey "r" "emacs-restart"}
    bind=NONE,Escape,setkeymode,default
    bind=CTRL,g,setkeymode,default
    key_mode=default

    # Written by Dux's settings app. Last, so that what's changed there
    # wins; source_optional skips a file that doesn't exist (yet).
    source_optional=./dms/layout.conf
    source_optional=./dms/outputs.conf
    source_optional=./dms/cursor.conf
    source_optional=./dms/input.conf
    source_optional=./dms/windowrules.conf
    source_optional=./dms/binds.conf
  '';

  # `mango -p` parses a config and fails on any error, clashing bindings
  # included, so a broken config fails the build rather than the session.
  # The ./dms files don't exist next to the store copy, so this checks
  # only the part above.
  mangoConfig = pkgs.runCommand "mango-config.conf" { nativeBuildInputs = [ mango ]; } ''
    cp ${pkgs.writeText "config.conf" configText} $out
    mango -c $out -p
  '';

  # Add ghostel to Dux/mango stock keys
  duxBinds = pkgs.runCommand "dux-mango-binds.conf" { } ''
    substitute ${osConfig.programs.dux-shell.package.src}/core/internal/config/embedded/mango-binds.conf $out \
      --replace-fail '{{TERMINAL_COMMAND}}' emacs-term
  '';
in
{
  config = lib.mkIf osConfig.my.desktop.mango.enable {
    xdg.configFile."mango/config.conf".source = mangoConfig;

    # Dux rewrites dms/binds.conf, so HM can't keep it as a store item. So,
    # copy the stock binds into place once, when the file doesn't yet exist.
    # after that Dux gets to have it.
    # To return to dux's defaults, rm ~/.config/mango/dms/binds.conf and switch
    home.activation.seedDuxMangoBinds = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      binds="${config.xdg.configHome}/mango/dms/binds.conf"
      if [ ! -e "$binds" ]; then
        run mkdir -p "$(dirname "$binds")"
        run install -m 644 ${duxBinds} "$binds"
      fi
    '';
  };
}
