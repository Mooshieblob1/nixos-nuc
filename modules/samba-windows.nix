{ lib, ... }:
{
  services.samba = {
    enable = true;
    openFirewall = true;

    # New: use structured settings instead of the deprecated `shares`
    settings = {
      global = {
        "server min protocol" = "SMB2";
        "map to guest" = "Bad User";
      };
      Stuff = {
        path = "/srv/nas";
        "browseable" = "yes";
        "read only" = "no";
        "create mask" = "0664";
        "directory mask" = "0775";
        "valid users" = "blob";
      };
    };
  };

  # WS-Discovery for Windows network browsing (correct name on 25.05)
  services.samba-wsdd.enable = true;

  # Tighten firewall; Samba opens its own ports
  networking.firewall.allowedTCPPorts = lib.mkForce [ 22 ];
  networking.firewall.allowedUDPPorts = lib.mkForce [ ];
}
