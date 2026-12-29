{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  normalUsers = lib.filterAttrs (_: user: user.isNormalUser or false) config.users.users;
  shellConfigCommands =
    lib.concatStringsSep "\n"
    (lib.mapAttrsToList (
        name: user: let
          home = user.home or "/home/${name}";
          group =
            if user.group or null != null
            then user.group
            else "users";
        in ''
          install -d -m 0755 -o ${lib.escapeShellArg name} -g ${lib.escapeShellArg group} ${lib.escapeShellArg "${home}/.config"}

          ln -sfn ${../config/helix} ${lib.escapeShellArg "${home}/.config/helix"}
          ln -sfn ${../config/zellij} ${lib.escapeShellArg "${home}/.config/zellij"}

          chown -h ${lib.escapeShellArg "${name}:${group}"} ${lib.escapeShellArg "${home}/.config/helix"} ${lib.escapeShellArg "${home}/.config/zellij"}
        ''
      )
      normalUsers);
in {
  imports = [
    inputs.nix-index-database.nixosModules.nix-index
  ];

  programs.fish = {
    enable = true;
    generateCompletions = false;
    interactiveShellInit = ''
      set fish_greeting

      bind --erase \ct
      bind \et fzf-file-widget

      function cat --wraps bat --description 'Use bat instead of cat'
        ${pkgs.bat}/bin/bat $argv
      end

      if command -q starship
        starship init fish | source
      end

      if command -q zoxide
        zoxide init fish --cmd cd | source
      end

      if command -q direnv
        direnv hook fish | source
      end

      if command -q nix-your-shell
        nix-your-shell fish | source
      end

      if command -q fzf
        fzf --fish | source
      end

    '';
    shellAliases = {
      htop = "btop";
      shutdown = "systemctl poweroff";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      cmd_duration = {
        disabled = false;
        format = "took [$duration]($style)";
        min_time = 1;
      };
      directory = {
        read_only = " locked";
        style = "purple";
        truncate_to_repo = true;
        truncation_length = 0;
        truncation_symbol = "repo: ";
      };
      hostname = {
        disabled = false;
        format = "[$hostname]($style) in ";
        ssh_only = false;
        ssh_symbol = "ssh ";
        style = "bold dimmed red";
      };
      scan_timeout = 10;
      status = {
        disabled = false;
        map_symbol = true;
      };
      sudo.disabled = true;
      username = {
        format = " [$user]($style)@";
        show_always = true;
        style_root = "bold red";
        style_user = "bold red";
      };
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.nix-index-database.comma.enable = true;

  users.defaultUserShell = pkgs.fish;

  environment = {
    systemPackages = with pkgs; [
      bat
      carapace
      eza
      fd
      fish
      fzf
      gitui
      nix-your-shell
      ripgrep
      starship
      yazi
      zellij
      zoxide
    ];
    sessionVariables = {
      EDITOR = "hx";
      VISUAL = "hx";
      NIX_PACKAGE_SEARCH_EXPERIMENTAL = "true";
    };
  };

  system.activationScripts.userShellConfig.text = shellConfigCommands;
}
