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
  home.packages = [ pkgs.wl-clipboard ];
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
      # Dux's key layout (the one it writes for mango), so both sessions
      # share one set of binds. Where the mango binding is a compositor
      # action, we use sway's nearest command. This replaces Home Manager's
      # default bindings rather than adding to them.
      keybindings =
        let
          dms = args: "exec dms ipc call ${args}";

          # Focus, move and output bindings exist for the arrows and for hjkl
          directions = {
            Left = "left";
            Down = "down";
            Up = "up";
            Right = "right";
            h = "left";
            j = "down";
            k = "up";
            l = "right";
          };
          arrows = lib.getAttrs [ "Left" "Down" "Up" "Right" ] directions;
          # Super+Ctrl+Up/Down move windows between workspaces (below)
          outputKeys = removeAttrs directions [
            "Up"
            "Down"
          ];
          # "<mods>+<key>" = command for its direction, for every key in keys
          perDirection =
            mods: command: keys:
            lib.mapAttrs' (key: dir: lib.nameValuePair "${mods}+${key}" (command dir)) keys;

          workspace = n: {
            "${mod}+${toString n}" = "workspace number ${toString n}";
            "${mod}+Shift+${toString n}" = "move container to workspace number ${toString n}";
          };
        in
        {
          # Applications
          "${mod}+Return" = "exec emacs-term";
          "${mod}+t" = "exec emacs-term";
          "${mod}+b" = "exec chromium";
          "${mod}+e" = ''mode "emacs"'';

          # Dux
          "${mod}+space" = dms "spotlight toggle";
          "Mod1+space" = dms "spotlight-bar toggle";
          "${mod}+v" = dms "clipboard toggle";
          "${mod}+m" = dms "dash toggle media";
          "${mod}+comma" = dms "settings focusOrToggle";
          "${mod}+n" = dms "notepad toggle";
          "${mod}+Shift+n" = dms "notepad toggleExpand";
          "${mod}+Ctrl+n" = dms "notifications toggle";
          "${mod}+y" = dms "dash toggle wallpaper";
          "${mod}+x" = dms "powermenu toggle";
          "${mod}+Shift+e" = dms "powermenu toggle";
          "${mod}+a" = dms "control-center toggle";
          "${mod}+d" = dms ''dash toggle ""'';
          "${mod}+Shift+c" = dms "color-picker toggle";
          "${mod}+Mod1+n" = dms "night toggle";
          "${mod}+Mod1+i" = dms "inhibit toggle";
          "${mod}+Shift+slash" = dms "keybinds toggle sway";
          "${mod}+Mod1+l" = dms "lock lock";
          "${mod}+Escape" = dms "lock lock"; # the old sway lock key
          "Ctrl+Mod1+Delete" = dms "processlist focusOrToggle";
          "Print" = "exec dms screenshot";
          "Ctrl+Print" = "exec dms screenshot full";
          "Mod1+Print" = "exec dms screenshot window";

          # Media keys; --locked: they work on the lock screen too
          "--locked XF86AudioRaiseVolume" = dms "audio increment 3";
          "--locked XF86AudioLowerVolume" = dms "audio decrement 3";
          "--locked XF86AudioMute" = dms "audio mute";
          "--locked XF86AudioMicMute" = dms "audio micmute";
          "--locked XF86AudioPlay" = dms "mpris playPause";
          "--locked XF86AudioPause" = dms "mpris playPause";
          "--locked XF86AudioPrev" = dms "mpris previous";
          "--locked XF86AudioNext" = dms "mpris next";
          "--locked XF86MonBrightnessUp" = dms ''brightness increment 5 ""'';
          "--locked XF86MonBrightnessDown" = dms ''brightness decrement 5 ""'';

          # Windows
          "${mod}+q" = "kill";
          "${mod}+f" = "fullscreen toggle"; # mango: maximise, which sway lacks
          "${mod}+Shift+space" = "floating toggle";
          "${mod}+Shift+t" = "floating toggle";
          "${mod}+g" = "sticky toggle"; # mango: show on every tag
          "${mod}+i" = "move scratchpad"; # mango: minimise
          "${mod}+Shift+i" = "scratchpad show";
          "${mod}+s" = "scratchpad show";
          "${mod}+r" = "reload";
          "${mod}+Tab" = "focus next";
          "${mod}+Shift+Tab" = "focus prev";
          "${mod}+minus" = "resize shrink width 50 px";
          "${mod}+equal" = "resize grow width 50 px";
          "${mod}+Ctrl+minus" = "resize shrink height 50 px";
          "${mod}+Ctrl+equal" = "resize grow height 50 px";

          # Layout
          "${mod}+Mod1+j" = "layout toggle all";
          "${mod}+Shift+Return" = "layout toggle split";
          "${mod}+Shift+equal" = "gaps inner current plus 1";
          "${mod}+Shift+minus" = "gaps inner current minus 1";
          "${mod}+Shift+g" = "gaps inner current toggle 2";

          # Workspaces (mango's tags), besides Super+1..9 below
          "${mod}+Mod1+Left" = "workspace prev";
          "${mod}+Mod1+Right" = "workspace next";
          "${mod}+Page_Up" = "workspace prev_on_output";
          "${mod}+Page_Down" = "workspace next_on_output";
          "${mod}+Ctrl+Up" = "move container to workspace prev";
          "${mod}+Ctrl+Down" = "move container to workspace next";
          "${mod}+Ctrl+i" = "move container to workspace prev";
          "${mod}+Ctrl+u" = "move container to workspace next";
        }
        // perDirection mod (dir: "focus ${dir}") directions
        // perDirection "${mod}+Shift" (dir: "move ${dir}") directions
        // perDirection "${mod}+Ctrl" (dir: "focus output ${dir}") outputKeys
        // perDirection "${mod}+Ctrl+Shift" (dir: "move container to output ${dir}") arrows
        // perDirection "${mod}+Mod1+Shift" (dir: "move ${dir} 50 px") arrows
        // lib.mergeAttrsList (map workspace (lib.range 1 9));
      # Super+e is a prefix key.
      # mode default makes the mode only last for 1 character
      modes = {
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
