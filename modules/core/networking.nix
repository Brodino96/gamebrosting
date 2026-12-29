{ ... }: {
  networking = {
    useDHCP = true;
    firewall = {
      enable = true;
      allowedUDPPorts = [];
      extraCommands = ''
        iptables -I nixos-fw -i br+ -p tcp --dport 53 -j nixos-fw-accept
        iptables -I nixos-fw -i br+ -p udp --dport 53 -j nixos-fw-accept
      '';
      interfaces.docker0 = {
        allowedTCPPorts = [
          53
        ];
        allowedUDPPorts = [
          53
        ];
      };
    };
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      # The uplink drops inbound UDP replies, so plain DNS stalls ~30s per lookup.
      DNS = [
        "1.1.1.1#cloudflare-dns.com"
        "1.0.0.1#cloudflare-dns.com"
        "2606:4700:4700::1111#cloudflare-dns.com"
        "2606:4700:4700::1001#cloudflare-dns.com"
      ];
      FallbackDNS = [
        "1.1.1.1#cloudflare-dns.com"
        "1.0.0.1#cloudflare-dns.com"
        "2606:4700:4700::1111#cloudflare-dns.com"
        "2606:4700:4700::1001#cloudflare-dns.com"
      ];
      DNSOverTLS = true;
      DNSStubListenerExtra = "172.17.0.1";
    };
  };
}
