{ pkgs, ... }: {
  time.timeZone = "Europe/Rome";
  i18n.defaultLocale = "en_US.UTF-8";
  system.stateVersion = "26.11";

  environment.systemPackages = with pkgs; [
    alejandra
    btop
    cloudflared
    curl
    gitMinimal
    helix
    just
    rsync
    sops
    zip
    unzip
  ];
}
