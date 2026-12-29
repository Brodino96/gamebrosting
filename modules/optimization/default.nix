{...}: {
  imports = [
    ./bpftune.nix
    ./fstrim.nix
    ./journald.nix
    ./oomd.nix
    ./sysctl.nix
  ];

  # powerManagement.cpuFreqGovernor = "performance";
  services.power-profiles-daemon.enable = false;
}
