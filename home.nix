{ config, lib, pkgs, inputs, ... }:

let
  enablePersonalApps = true;
in
{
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
    orca-slicer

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
      };
    };

    bash = {
      enable = true;
      shellAliases = {
        btw = "echo I use nixos, btw";
        ll = "ls -alh";
        zed = "zeditor";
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
        zed = "zeditor";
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

  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    font = {
      name = "Inter";
      size = 11;
    };
    iconTheme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-icon-theme;
    };
  };

  dconf.settings."org/gnome/desktop/interface".icon-theme =
    config.gtk.iconTheme.name;

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
  };

  xdg.configFile."noctalia/palettes/Charcoal-Blue.json".source =
    ./theme/Charcoal-Blue.json;

  xdg.configFile."noctalia/appearance.toml".text = ''
    [theme]
    mode = "dark"
    source = "custom"
    custom_palette = "Charcoal-Blue"
  '';

  xdg.dataFile."applications/dev.noctalia.luciole.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Luciole
    GenericName=Gerenciador de arquivos
    Comment=Navegar e gerenciar arquivos
    Exec=/run/current-system/sw/bin/luciole %F
    Icon=system-file-manager
    Terminal=false
    Categories=System;FileTools;FileManager;
    MimeType=inode/directory;application/zip;application/x-tar;application/x-7z-compressed;application/vnd.rar;application/x-rar-compressed;application/gzip;application/x-compressed-tar;application/x-bzip2-compressed-tar;application/x-xz-compressed-tar;application/x-bzip2;application/x-xz;application/zstd;
    StartupNotify=true
    StartupWMClass=dev.noctalia.luciole
  '';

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

  xdg.configFile."noctalia/recording.toml".text = ''
    [shell.screenshot]
    directory = "${config.xdg.userDirs.pictures}/Screenshots"

    [plugin_settings."noctalia/screen_recorder"]
    directory = "${config.xdg.userDirs.videos}/Recordings"
  '';

  home.activation.captureDirectories = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p -- ${lib.escapeShellArg "${config.xdg.userDirs.pictures}/Screenshots"} ${lib.escapeShellArg "${config.xdg.userDirs.videos}/Recordings"}
  '';

  xdg.configFile."noctalia/wallpaper.toml" =
    lib.mkIf (builtins.pathExists ./assets/wallpaper.jpg) {
      text = ''
        [wallpaper]
        enabled = true
        default.path = "${./assets/wallpaper.jpg}"
      '';
    };

  xdg = {
    enable = true;

    userDirs = {
      enable = true;
      createDirectories = true;

      desktop = "${config.home.homeDirectory}/Área de Trabalho";
      documents = "${config.home.homeDirectory}/Documentos";
      download = "${config.home.homeDirectory}/Downloads";
      music = "${config.home.homeDirectory}/Músicas";
      pictures = "${config.home.homeDirectory}/Imagens";
      videos = "${config.home.homeDirectory}/Vídeos";
      publicShare = "${config.home.homeDirectory}/Público";
      templates = "${config.home.homeDirectory}/Modelos";
    };
  };
}
