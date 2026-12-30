{ ... }:

{
  programs.chromium = {
    enable = true;
    extensions = [
      { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # uBlock Origin Lite
      { id = "ecabifbgmdmgdllomnfinbmaellmclnh"; } # Reader View
      { id = "eimadpbcbfnmbkopoojfekhnkhdbieeh"; } # Dark Reader
      { id = "eiaeiblijfjekdanodkjadfinkhbfgcd"; } # NordPass
    ];
    commandLineArgs = [
      # chromium picks where to keep its encryption key from the desktop,
      # eg KWallet if that's running, or its own "basic" one on the WMs.
      # But KWallet doesn't normally run on the WMs, so maybe just
      # use the same one everywhere if we're desktop-hopping a lot.
      # "--password-store=basic"
      "--ozone-platform-hint=wayland"
      "--enable-features=VaapiVideoDecodeLinuxGL,AcceleratedVideoEncoder"
      "--enable-gpu-rasterization"
      "--enable-zero-copy"
      "--ignore-gpu-blocklist"
    ];
  };
}
