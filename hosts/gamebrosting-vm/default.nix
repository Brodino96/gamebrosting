{
  lib,
  modulesPath,
  ...
}: {
  imports = [
    "${modulesPath}/virtualisation/qemu-vm.nix"
    ../../modules/profiles/server-base.nix
  ];

  networking = {
    hostName = "gamebrosting-vm";
    firewall.enable = lib.mkForce false;
  };

  virtualisation = {
    diskSize = 16 * 1024;
    memorySize = 4096;
    forwardPorts = [
      {
        from = "host";
        host.address = "127.0.0.1";
        host.port = 2222;
        guest.port = 22;
      }
    ];
  };
}
