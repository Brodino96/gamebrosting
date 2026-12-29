{...}: {
  boot.kernel.sysctl = {
    "fs.file-max" = 2097152;
    "kernel.nmi_watchdog" = 0;
    "kernel.unprivileged_userns_clone" = 1;
    "net.core.rmem_max" = 2500000;
    "net.core.wmem_max" = 2500000;
    "vm.max_map_count" = 16777216;
  };
}
