{ ... }:
{
  # CUPS for general / driverless IPP printing
  services.printing.enable = true;

  # mDNS, so the printer can be found on the network
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
