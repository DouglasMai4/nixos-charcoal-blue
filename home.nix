{ config, lib, pkgs, inputs, ... }:

let
  enablePersonalApps = true;
in
{
  imports = [ ./home/desktop.nix ];

  home.username = "douglas";
  home.homeDirectory = "/home/douglas";
  home.stateVersion = "26.11";

  home.sessionVariables.PNPM_HOME = "${config.xdg.dataHome}/pnpm";
  home.sessionPath = [
    "$HOME/go/bin"
    "$HOME/.cargo/bin"
    "${config.xdg.dataHome}/pnpm"
  ];

  home.packages = with pkgs; lib.optionals enablePersonalApps [
    discord
    spotify
    zapfast

    freecad
    inputs.nixpkgs-unstable.legacyPackages.${stdenv.hostPlatform.system}.orca-slicer

    zed-editor
    beekeeper-studio
    bruno
    go
    gopls
    nodejs
    fnm
    (lib.hiPrio corepack)
    rustup
    gcc
    gnumake
    pkg-config
    ripgrep
    fd
    jq
  ];

  programs = {
    git = {
      enable = true;
      settings = {
        user = {
          name = "Douglas Maia";
          email = "douglasmai4@protonmail.com";
        };
        init.defaultBranch = "main";
        core.editor = "nvim";
      };
    };

    bash = {
      enable = true;
      shellAliases = {
        btw = "echo I use nixos, btw";
        ll = "ls -alh";
        rebuild = "sudo nixos-rebuild switch --flake path:/etc/nixos#nixos-btw";
      };
      initExtra = ''
        if command -v fnm >/dev/null 2>&1; then
          eval "$(fnm env --use-on-cd --shell bash)"
        fi
      '';
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        size = 10000;
        save = 10000;
        share = true;
        ignoreDups = true;
      };

      oh-my-zsh = {
        enable = true;
        theme = "";
        plugins = [ "git" "sudo" "docker" "kubectl" ];
      };

      shellAliases = {
        btw = "echo I use nixos, btw";
        ll = "ls -alh";
        rebuild = "sudo nixos-rebuild switch --flake path:/etc/nixos#nixos-btw";
      };

      initContent = ''
        if command -v fnm >/dev/null 2>&1; then
          eval "$(fnm env --use-on-cd --shell zsh)"
        fi

        if [[ -r "$ZDOTDIR/.zshrc.local" ]]; then
          source "$ZDOTDIR/.zshrc.local"
        fi
      '';
    };

    starship = {
      enable = true;
      enableZshIntegration = true;

      settings = {
        add_newline = true;
        format = "$directory$git_branch$git_status$line_break$character";

        directory = {
          style = "bold #82b4f8";
          truncation_length = 3;
          truncate_to_repo = false;
        };

        git_branch = {
          symbol = " ";
          style = "#b4b7c1";
          format = "[$symbol$branch]($style) ";
        };

        git_status = {
          style = "#e0bb80";
          format = "([$all_status$ahead_behind]($style) )";
        };

        character = {
          success_symbol = "[➜](bold #9bc7ff)";
          error_symbol = "[➜](bold #ef8585)";
          vimcmd_symbol = "[←](bold #a6c49c)";
        };
      };
    };
  };

  xdg.configFile."nvim/init.lua".source = ./config/nvim/init.lua;

  xdg.configFile."noctalia/dock.toml".source =
    (pkgs.formats.toml {}).generate "noctalia-dock.toml" {
      dock.pinned = [
        "dev.noctalia.luciole"
        "firefox"
        "kitty"
      ] ++ lib.optionals enablePersonalApps [
        "Zed"
        "Bruno"
        "Beekeeper Studio"
        "ZapFast"
      ];
    };
}
