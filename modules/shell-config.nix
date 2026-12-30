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
    shellInit = ''
      if test -f "$HOME/.local/bin/env.fish"
        source "$HOME/.local/bin/env.fish"
      end

      if test -f "$HOME/.cargo/env.fish"
        source "$HOME/.cargo/env.fish"
      end

      set -gx BUN_INSTALL "$HOME/.bun"

      for path_entry in "$BUN_INSTALL/bin" "$HOME/.cargo/bin" "$HOME/.lmstudio/bin"
        if test -d "$path_entry"
          fish_add_path "$path_entry"
        end
      end

      if command -q podman
        set -gx DBX_CONTAINER_MANAGER podman
      end
    '';
    interactiveShellInit = ''
      set fish_greeting

      set --global fish_color_autosuggestion brblack
      set --global fish_color_cancel -r
      set --global fish_color_command normal
      set --global fish_color_comment red
      set --global fish_color_cwd green
      set --global fish_color_cwd_root red
      set --global fish_color_end green
      set --global fish_color_error brred
      set --global fish_color_escape brcyan
      set --global fish_color_history_current --bold
      set --global fish_color_host normal
      set --global fish_color_host_remote yellow
      set --global fish_color_normal normal
      set --global fish_color_operator brcyan
      set --global fish_color_param cyan
      set --global fish_color_quote yellow
      set --global fish_color_redirection cyan --bold
      set --global fish_color_search_match white --background=brblack
      set --global fish_color_selection white --bold --background=brblack
      set --global fish_color_status red
      set --global fish_color_user brgreen
      set --global fish_color_valid_path --underline
      set --global fish_pager_color_completion normal
      set --global fish_pager_color_description yellow -i
      set --global fish_pager_color_prefix normal --bold --underline
      set --global fish_pager_color_progress brwhite --background=cyan
      set --global fish_pager_color_selected_background -r

      bind --erase \ct
      bind \et fzf-file-widget

      if command -q paru
        alias remove 'paru -Rsn --noconfirm'
      end

      function cat --wraps bat --description 'Use bat instead of cat'
        ${pkgs.bat}/bin/bat $argv
      end

      if status is-interactive
        set -gx ZELLIJ_AUTO_EXIT true
        set -gx ZELLIJ_AUTO_ATTACH true

        if command -q zellij; and not set -q ZELLIJ
          zellij
        end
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
      nano
      nix-your-shell
      ripgrep
      starship
      yazi
      zellij
      zoxide
    ];
    sessionVariables = {
      EDITOR = "nano";
      VISUAL = "hx";
      NIX_PACKAGE_SEARCH_EXPERIMENTAL = "true";
    };
  };

  system.activationScripts.userShellConfig.text = shellConfigCommands;
}
