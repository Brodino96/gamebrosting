{...}: {
  imports = [
    ../options.nix
    ../core/base.nix
    ../core/networking.nix
    ../core/nix.nix
    ../admin-users.nix
    ../shell-config.nix
    ../cachy-kernel.nix
    ./compose-stacks.nix
    ../services/docker.nix
    ../services/ssh.nix
    ../optimization
  ];
}
