{ config, ... }:

{
  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";

    # Declaratively install extensions via Firefox enterprise policies
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "addon@darkreader.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
          installation_mode = "force_installed";
        };
        "nordpass@nordpass.com" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/nordpass-password-manager/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };

    profiles.default = {
      id = 0;
      isDefault = true;
      settings = {
        # dark-theme & hardware acceleration preferences
        "widget.dmabuf.force-enabled" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "browser.startup.page" = 3; # Restore previous session
        "browser.aboutConfig.showWarning" = false;
      };
    };
  };

  # Ensure native Wayland rendering
  home.sessionVariables.MOZ_ENABLE_WAYLAND = "1";
}
