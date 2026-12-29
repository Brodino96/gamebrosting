{config, ...}: {
  disko.devices.disk.os = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-Lexar_SSD_NM790_1TB_PCM520R002493P220J";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = ["umask=0077"];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    supportedFilesystems = ["zfs"];
    zfs = {
      package = config.boot.kernelPackages.zfs_cachyos;
      extraPools = ["warehouse"];
    };
  };

  services.zfs.autoScrub = {
    enable = true;
    interval = "monthly";
    pools = ["warehouse"];
  };
}
