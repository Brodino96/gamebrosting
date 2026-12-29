{ flakeNixConfig, ... }: {
  # The Nix package/runtime is provided by determinate.nixosModules.default.
  nix = {
    channel.enable = false;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
    settings = {
      experimental-features = ["nix-command" "flakes"];
      trusted-users = ["root" "@wheel"];
      substituters = flakeNixConfig.substituters;
      trusted-public-keys =
        [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        ]
        ++ flakeNixConfig.extra-trusted-public-keys;
    };
  };
}
