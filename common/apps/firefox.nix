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

    profiles.default.settings = {
      # startup & hardware acceleration preferences
      "browser.startup.page" = 3; # Restore previous session
      "browser.aboutConfig.showWarning" = false;
    };
  };
}
