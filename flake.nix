{
  description = "GameBrosting NixOS host flake";

  nixConfig = {
    substituters = [
      "https://install.determinate.systems?priority=20"
      "https://cache.nixos.org?priority=40"
      "https://nix-community.cachix.org?priority=41"
      "https://numtide.cachix.org?priority=43"
      "https://cache.xinux.uz?priority=44"
    ];
    extra-trusted-public-keys = [
      "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
      "cache.xinux.uz:BXCrtqejFjWzWEB9YuGB7X2MV4ttBur1N8BkwQRdH+0="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    determinate,
    disko,
    sops-nix,
    nixos-facter-modules,
    nix-cachyos-kernel,
    ...
  }: let
    system = "x86_64-linux";
    flakeNixConfig = (import ./flake.nix).nixConfig;
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
        nix-cachyos-kernel.overlays.pinned
      ];
    };

    facterReportPath = ./hosts/gamebrosting/facter.json;
    facterModules =
      if builtins.pathExists facterReportPath
      then [
        nixos-facter-modules.nixosModules.facter
        {facter.reportPath = facterReportPath;}
      ]
      else [];
  in {
    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      packages = with pkgs; [
        age
        alejandra
        cloudflared
        gitMinimal
        just
        nixos-anywhere
        rsync
        sops
      ];

      shellHook = ''
        export SOPS_AGE_KEY_FILE="$PWD/secrets/gamebrosting-host.age"
      '';
    };

    nixosModules = {
      compose-stack = ./modules/compose-stack.nix;
      options = ./modules/options.nix;
      server-base = ./modules/profiles/server-base.nix;
    };

    nixosConfigurations = {
      gamebrosting = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs facterReportPath flakeNixConfig;
        };
        modules =
          [
            disko.nixosModules.disko
            determinate.nixosModules.default
            sops-nix.nixosModules.sops
            {
              nixpkgs.overlays = [
                inputs.nix-cachyos-kernel.overlays.pinned
              ];
            }
            ./modules/compose-stack.nix
            ./hosts/gamebrosting
          ]
          ++ facterModules;
      };

      gamebrosting-vm = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs facterReportPath flakeNixConfig;
        };
        modules =
          [
            determinate.nixosModules.default
            {
              nixpkgs.overlays = [
                inputs.nix-cachyos-kernel.overlays.pinned
              ];
            }
            ./modules/compose-stack.nix
            ./hosts/gamebrosting-vm
          ]
          ++ facterModules;
      };
    };

    packages.${system}.gamebrosting-vm = self.nixosConfigurations.gamebrosting-vm.config.system.build.vm;
    apps.${system}.gamebrosting-vm = {
      type = "app";
      program = "${self.packages.${system}.gamebrosting-vm}/bin/run-gamebrosting-vm-vm";
    };
  };
}
