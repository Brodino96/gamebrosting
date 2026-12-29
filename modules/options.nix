{ lib, ... }: {
  options.gamebrosting.repoPath = lib.mkOption {
    type = lib.types.str;
    default = "/etc/nixos/gamebrosting";
  };
}
