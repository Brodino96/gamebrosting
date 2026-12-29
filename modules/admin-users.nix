{ lib, pkgs, ... }: let
  adminGroups = ["wheel" "docker"];

in {

  users.users.brodino = {
    isNormalUser = true;
    extraGroups = adminGroups;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE6SnVvdhxFtN0SaiF7JekRz7BQIM1rnUDjdJ4kkdfex"
    ];
  };
  users.users.dreamingcodes = {
    isNormalUser = true;
    extraGroups = adminGroups;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAj442TY64jadLsSfr7BDL1MIgilS05sVJRttu+a0z+N me@dreaming.codes"
    ];
  };

  security.sudo.wheelNeedsPassword = false;
}
