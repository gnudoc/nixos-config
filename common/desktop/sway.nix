{
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  theme = import ../theme.nix;
  c = theme.colors;
  inherit (osConfig.services.xserver) xkb;
  # so we don't have to use config = rec {...}
  mod = "Mod4";
in
{
  home.packages = [
    pkgs.grim
    pkgs.slurp
    pkgs.wl-clipboard
    pkgs.brightnessctl
  ];
  wayland.windowManager.sway = {
    enable = true;
    # Use the sway that programs.sway installs (system/desktop.nix) rather
    # than building a second, differently wrapped copy for the user profile.
    package = osConfig.programs.sway.package;
    checkConfig = false;
    config = {
      modifier = mod;
      bars = [ ]; # disable sway's bar, allow dux to draw the bar
      fonts = {
        names = [ "Noto Sans" ];
        size = 10.0;
      };
      input = {
        "type:keyboard" = {
          xkb_layout = xkb.layout;
          xkb_variant = xkb.variant;
          xkb_options = xkb.options;
        };
        "type:touchpad" = {
          dwt = "enabled";
          tap = "enabled";
          natural_scroll = "disabled";
          middle_emulation = "enabled";
        };
      };
      output = {
        "eDP-1" = {
          position = "0,0";
          scale = "1";
        };
      };
      gaps = {
        inner = 2;
        outer = 5;
      };
      window = {
        border = 2;
        titlebar = false;
        commands = [
          {
            command = "opacity 0.95";
            criteria = {
              class = ".*";
            };
          }
          {
            command = "opacity 0.95";
            criteria = {
              app_id = ".*";
            };
          }
          {
            command = "opacity 0.99";
            criteria = {
              app_id = "chromium";
            };
          }
        ];
      };
      floating = {
        border = 1;
        titlebar = true;
      };
      colors = {
        focused = {
          border = "#${c.cyan}";
          background = "#${c.cyan}";
          text = "#${c.black}";
          indicator = "#${c.cyan}";
          childBorder = "#${c.cyan}";
        };
      };
      # mkOptionDefault: *add to* (don't replace) home-manager's default bindings
      keybindings = lib.mkOptionDefault {
        "${mod}+Escape" = "exec dms ipc call lock lock";
        "${mod}+b" = "exec chromium";
        "${mod}+r" = "exec dms ipc call spotlight toggle";
        "${mod}+q" = "kill";
        "${mod}+m" = "exit";
        "${mod}+Tab" = "layout tabbed";
        "${mod}+Shift+Tab" = "layout toggle split";
        "${mod}+Return" = "exec emacs-term";
        "${mod}+e" = ''mode "emacs"'';
        "${mod}+s" = "exec dms ipc call powermenu toggle";

        "XF86AudioRaiseVolume" =
          "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioLowerVolume" =
          "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        "XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        "XF86MonBrightnessUp" = "exec brightnessctl s 5%+";
        "XF86MonBrightnessDown" = "exec brightnessctl s 5%-";
        "Print" = ''exec grim -g "$(slurp -d)"'';
        "Shift+Print" = ''exec grim -g "$(slurp)" - | tee "$HOME/$(date +'%s_grim.png')" | wl-copy'';
      };
      # Super+e is a prefix key.
      # mode default makes the mode only last for 1 character
      modes = lib.mkOptionDefault {
        emacs = {
          e = "exec emacs-scratch, mode default";
          d = "exec emacs-dired, mode default";
          g = "exec emacs-magit, mode default";
          t = "exec emacs-term, mode default";
          r = "exec emacs-restart, mode default";
          Escape = "mode default";
          "Ctrl+g" = "mode default";
        };
      };
    };
    extraConfig = ''
      bindgesture swipe:3:right workspace prev
      bindgesture swipe:3:left workspace next
    '';
  };
}
