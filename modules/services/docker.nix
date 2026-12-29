{...}: {
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      bip = "172.17.0.1/16";
      dns = ["172.17.0.1"];
      # Keep host.docker.internal resolution stable for compose containers.
      "host-gateway-ips" = ["172.17.0.1"];
    };
    autoPrune = {
      enable = true;
      dates = "weekly";
      # Pelican uses local images as-is, so one no server uses yet must survive the prune.
      flags = ["--all"];
    };
  };

  systemd.services.docker = {
    restartIfChanged = false;
    stopIfChanged = false;
  };
}
