{...}: {
  imports = [
    ../../modules/profiles/server-base.nix
    ../../modules/secrets.nix
    ../../modules/cloudflared-token-tunnel.nix
    ./disk-config.nix
  ];

  networking.hostName = "gamebrosting";
  networking.hostId = "33768edd";
  networking.domain = "brodino.net";

  services.fwupd.enable = true;
}
