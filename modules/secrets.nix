{config, ...}: {
  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    age.keyFile = "${config.gamebrosting.repoPath}/secrets/gamebrosting-host.age";
    secrets = {
      cloudflare_tunnel_token = {};
    };
    templates."cloudflared-token-env" = {
      owner = "root";
      group = "root";
      mode = "0400";
      content = ''
        TUNNEL_TOKEN=${config.sops.placeholder.cloudflare_tunnel_token}
      '';
    };
  };
}
