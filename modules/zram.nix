{ ... }:
{
  zramSwap = {
    enable = true;
    memoryPercent = 50;   # ~2GB compressed swap on 4GB RAM
    priority = 100;
  };

  services.journald.extraConfig = ''
    SystemMaxUse=100M
    RuntimeMaxUse=50M
  '';
}
