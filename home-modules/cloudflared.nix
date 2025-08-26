{ pkgs, ... }:
{
  home.packages = [ pkgs.cloudflared ];

  systemd.user.services.cloudflared = {
    Unit = {
      Description = "Cloudflared Tunnel (user service)";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      EnvironmentFile = "%h/.config/cloudflared/cloudflared.env";
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token ${"$"}{TUNNEL_TOKEN}";
      Restart = "always";
      RestartSec = 5;
    };
    Install = { WantedBy = [ "default.target" ]; };
  };

  # Start user services on HM switch without relogin
  systemd.user.startServices = "sd-switch";
}
