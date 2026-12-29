{ config, pkgs, ... }: {
  systemd.services.cloudflared-tunnel = {
    description = "Cloudflare remotely-managed tunnel";
    wantedBy = ["multi-user.target"];
    after = ["network-online.target" "sops-nix.service"];
    wants = ["network-online.target"];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token \${TUNNEL_TOKEN}";
      EnvironmentFile = config.sops.templates."cloudflared-token-env".path;
      Restart = "on-failure";
      RestartSec = 5;
      DynamicUser = true;
    };
  };
}
