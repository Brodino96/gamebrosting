{config, ...}: {
  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    age.keyFile = "${config.gamebrosting.repoPath}/secrets/gamebrosting-host.age";
    secrets = {
      cloudflare_tunnel_token = {};
      cloudflare_dns_api_token = {};
      vaultwarden_admin_token = {};
    };
    templates."cloudflared-token-env" = {
      owner = "root";
      group = "root";
      mode = "0400";
      content = ''
        TUNNEL_TOKEN=${config.sops.placeholder.cloudflare_tunnel_token}
      '';
    };
    templates."traefik-env" = {
      owner = "root";
      group = "root";
      mode = "0400";
      content = ''
        CF_DNS_API_TOKEN='${config.sops.placeholder.traefik_cloudflare_dns_api_token}'
      ''
    };
    templates."vaultwarden-env" = {
      owner = "root";
      group = "root";
      mode = "0400";
      content = ''
        ADMIN_TOKEN='${config.sops.placeholder.vaultwarden_admin_token}'
      '';
    };
    templates."cloduflare-ddns-env" = {
      owner = "root";
      group = "root";
      mode = "0400";
      content = ''
        CLOUDFLARE_API_TOKEN='${config.sops.placeholder.cloudflare_ddns_api_token}'
      '';
    };
    templates."grafana-env" = {
      owner = "root";
      group = "root";
      mode = "0400";
      content = ''
        GF_SECURITY_ADMIN_PASSWORD='${config.sops.placeholder.grafana_admin_password}'
      '';
    };
  };
}
