{ config, lib, pkgs, inputs, ... }:

let
  toml = pkgs.formats.toml {};
  enableGaming = true;

  saveOutputs = pkgs.writeShellApplication {
    name = "save-outputs";
    runtimeInputs = with pkgs; [ jq kanshi libnotify util-linux ];
    text = ''
      config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/kanshi"
      mkdir -p "$config_dir/profiles"

      outputs=$(umbriel outputs --json | jq 'if type == "array" then . else .ok end')
      profile=$(jq -r '[.[].name] | sort | join("_") | gsub("[^A-Za-z0-9_]"; "_")' <<<"$outputs")

      {
        printf 'profile %s {\n' "$profile"
        jq -r '.[] | if .enabled
          then "  output \"\(.name)\" enable position \(.position.x),\(.position.y) scale \(.scale) transform \(.transform)"
          else "  output \"\(.name)\" disable" end' <<<"$outputs"
        printf '}\n\n'
      } > "$config_dir/profiles/$profile"

      cat "$config_dir"/profiles/* > "$config_dir/config"

      if ! kanshictl reload >/dev/null 2>&1; then
        setsid -f kanshi >/dev/null 2>&1
      fi
      noctalia msg greeter-sync >/dev/null 2>&1 || true

      notify-send -i video-display "Monitores" "Arranjo salvo para $profile"
    '';
  };

  saveOutputsDesktop = pkgs.makeDesktopItem {
    name = "save-outputs";
    desktopName = "Salvar monitores";
    comment = "Salvar o arranjo atual dos monitores";
    exec = "save-outputs";
    icon = "video-display";
    categories = [ "Settings" "HardwareSettings" ];
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./modules/gpu.nix
    inputs.umbriel.nixosModules.default
    inputs.noctalia.nixosModules.default
    inputs.luciole.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.lanzaboote.nixosModules.lanzaboote
  ];

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      timeout = 2;
    };

    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      autoGenerateKeys.enable = true;
      autoEnrollKeys.enable = true;
    };

    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];
  };


  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nixpkgs.config.allowUnfree = true;

  networking.hostName = "nixos-btw";
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    allowedUDPPorts = [ 5353 ];
    extraCommands = ''
      iptables -A nixos-fw -p udp -s 192.168.0.0/16 --sport 5353 --dport 32768:60999 -j nixos-fw-accept
    '';
  };

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "pt_BR.UTF-8";
  console.keyMap = "br-abnt2";

  charcoal.gpu.vendors = lib.mkDefault [ "intel" ];

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    graphics = {
      enable = true;
      enable32Bit = enableGaming;
    };
    enableRedistributableFirmware = true;
  };
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.fwupd.enable = true;
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa = {
      enable = true;
      support32Bit = enableGaming;
    };
  };

  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  users.users.douglas = {
    isNormalUser = true;
    description = "Douglas Maia";
    extraGroups = [ "wheel" "networkmanager" "docker" ];
    shell = pkgs.zsh;
  };

  users.users.stephanie = {
    isNormalUser = true;
    description = "Stephanie";
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.zsh;
  };

  virtualisation.docker.enable = true;

  services = {
    printing.enable = true;
    gvfs.enable = true;
    accounts-daemon.enable = true;
    flatpak.enable = true;
    openssh.enable = false;
  };

  programs = {
    umbriel.enable = true;
    noctalia.enable = true;
    luciole.enable = true;
    firefox.enable = true;
    onlyoffice.enable = true;
    zsh.enable = true;
    nix-ld.enable = true;
    steam.enable = enableGaming;
    dconf.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = lib.mkDefault [ "gtk" ];
  };

  xdg.mime.defaultApplications =
    lib.genAttrs [
      "application/msword"
      "application/rtf"
      "application/vnd.ms-excel"
      "application/vnd.ms-powerpoint"
      "application/vnd.oasis.opendocument.presentation"
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.oasis.opendocument.text"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.openxmlformats-officedocument.presentationml.slideshow"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "text/csv"
    ] (_: "onlyoffice-desktopeditors.desktop")
    // lib.genAttrs [
      "video/mp4"
      "video/mpeg"
      "video/ogg"
      "video/quicktime"
      "video/webm"
      "video/x-flv"
      "video/x-matroska"
      "video/x-ms-wmv"
      "video/x-msvideo"
    ] (_: "io.github.celluloid_player.Celluloid.desktop")
    // {
      "application/pdf" = "firefox.desktop";
    };

  environment.systemPackages = with pkgs; [
    kitty
    neovim
    git
    curl
    wget
    unzip
    openssl
    tree
    fastfetch
    btop
    docker-compose

    xwayland
    bibata-cursors
    colloid-icon-theme
    wl-clipboard
    playerctl
    brightnessctl
    libnotify
    pavucontrol
    celluloid

    gpu-screen-recorder
    slurp
    wdisplays
    sbctl
    kanshi
    saveOutputs
    saveOutputsDesktop
    wlr-randr
  ];

  fonts = {
    packages = with pkgs; [
      inter
      carlito
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      sansSerif = [ "Inter" "Noto Sans" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
  environment.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordless-sync-users = [ "douglas" ];
    settings = {
      keyboard.layout = "br";
      appearance = {
        scheme = "Synced";
        wallpaper = {
          blur = 0.75;
          tint = 0.35;
        };
      };
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
    };
  };

  environment.etc."xdg/umbriel/config.toml".source =
    toml.generate "umbriel.toml" {
      general.autostart = [ "noctalia" "kanshi" ];

      input = {
        keyboard.layout = "br";
        cursor = {
          theme = "Bibata-Modern-Ice";
          size = 24;
        };
        touchpad = {
          tap = true;
          natural_scroll = true;
          disable_while_typing = true;
          scroll_method = "two_finger";
        };
      };

      layout = {
        mode = "dwindle";
        gap = 8;
      };

      appearance = {
        prefer_no_csd = true;
        border_width = 1;
        corner_radius = 12;
        blur = {
          enabled = true;
          optimized = true;
          radius = 5;
          passes = 2;
        };
      };
      colors = {
        background = "#191a1c";
        text_primary = "#e2e4e7";
        text_muted = "#a3a8af";
        accent_primary = "#82b4f8";
        accent_secondary = "#9bc7ff";
        warning = "#e0bb80";
        error = "#ef8585";
        border = {
          focused = "#82b4f8";
          unfocused = "#3b3e44";
          outer = "#191a1c";
        };
      };
      animation.layers.enabled = false;

      window_rule = [
        {
          match.app_id = "^kitty$";
          blur = true;
        }
      ];

      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-.*|notification|dock|panel|attached-panel|osd)$";
          blur = true;
          blur_ignore_alpha = 0.6;
          blur_optimized = false;
        }
      ];

      keybinds = {
        "Mod" = "spawn noctalia msg panel-toggle launcher";
        "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
        "Mod+Return" = "spawn kitty";
        "Mod+E" = "spawn luciole";
        "Mod+S" = "spawn noctalia msg panel-toggle control-center";
        "Mod+Comma" = "spawn noctalia msg settings-toggle";
        "Mod+L" = "spawn noctalia msg session lock";
        "Mod+W" = "spawn noctalia msg panel-toggle wallpaper";
        "Mod+Shift+W" = "spawn noctalia msg panel-toggle noctalia/wallhaven:browser";

        "Mod+V" = "spawn noctalia msg panel-toggle clipboard";
        "Mod+Shift+C" = "spawn noctalia msg color-pick";

        "Print" = "spawn noctalia msg screenshot-region";
        "Shift+Print" = "spawn noctalia msg screenshot-fullscreen pick";
        "Alt+Print" = "spawn noctalia msg screenshot-window";
        "Mod+Shift+A" = "spawn noctalia msg screenshot-annotate";
        "Mod+Shift+R" = "spawn noctalia msg plugin noctalia/screen_recorder:service all toggle";
        "Mod+Ctrl+R" = "spawn noctalia msg plugin noctalia/screen_recorder:service all start region";

        "Mod+Q" = "window-close";
        "Mod+F" = "window-toggle-fullscreen";
        "Mod+T" = "window-toggle-floating";
        "Mod+O" = "overview-toggle";
        "Mod+Left" = "window-focus-left";
        "Mod+Right" = "window-focus-right";
        "Mod+Up" = "window-focus-up";
        "Mod+Down" = "window-focus-down";
        "Mod+Shift+Left" = "window-swap-left";
        "Mod+Shift+Right" = "window-swap-right";
        "Mod+Shift+Up" = "window-swap-up";
        "Mod+Shift+Down" = "window-swap-down";
        "Alt+Tab" = "spawn noctalia msg window-switcher hold";
        "Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";
        "Mod+Escape" = "session-quit";

        "XF86AudioRaiseVolume" = "spawn noctalia msg volume-up";
        "XF86AudioLowerVolume" = "spawn noctalia msg volume-down";
        "XF86AudioMute" = "spawn noctalia msg volume-mute";
        "XF86AudioPlay" = "spawn playerctl play-pause";
        "XF86AudioNext" = "spawn playerctl next";
        "XF86AudioPrev" = "spawn playerctl previous";
        "XF86MonBrightnessUp" = "spawn noctalia msg brightness-up";
        "XF86MonBrightnessDown" = "spawn noctalia msg brightness-down";
      } // builtins.listToAttrs (lib.concatMap (n: [
        {
          name = "Mod+${toString n}";
          value = "workspace-switch --index ${toString n}";
        }
        {
          name = "Mod+Shift+${toString n}";
          value = "window-move-to-workspace --index ${toString n}";
        }
      ]) (lib.range 1 9));
    };

  environment.etc."xdg/noctalia/config.toml".source =
    toml.generate "noctalia.toml" {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Tokyo-Night";
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [ "luciole" "gtk3" "gtk4" ];
        };
      };

      shell = {
        font_family = "Inter";
        polkit_agent = true;
        greeter_sync.auto_sync = true;
        corner_radius_scale = 1.0;
        card_borders = true;
        animation.enabled = true;

        app_icon_source = "desktop";
        launcher = {
          colorize_icons = false;
          show_app_origin_indicator = false;
        };
        window_switcher.colorize_icons = false;
        screen_time_colorize_icons = false;
        polkit_colorize_icons = false;

        clipboard_enabled = true;
        clipboard_history_max_entries = 100;
        clipboard_confirm_clear_history = true;
        clipboard_keep_from_closed_apps = true;

        screenshot = {
          save_to_file = true;
          copy_to_clipboard = true;
          directory = "";
          format = "png";
          freeze_screen = true;
          annotate = false;
        };

        panel = {
          transparency_mode = "soft";
          borders = true;
          border_color = "outline_variant";
          border_width = 1.0;
          shadow = true;
          control_center_placement = "floating";
          control_center_position = "auto";
          open_near_click_control_center = true;
          floating_offset = 8;
        };
      };

      notification = {
        colorize_icons = false;
        position = "bottom_right";
      };
      osd = {
        position = "bottom_center";
        offset_y = 64;
      };
      audio.colorize_icons = false;

      bar = {
        order = [ "default" ];
        default = {
          position = "top";
          thickness = 30;
          margin_edge = 6;
          margin_ends = 10;
          padding = 10;
          widget_spacing = 9;
          background_opacity = 0.86;
          compositor_blur = true;
          concave_edge_corners = false;
          radius = 12;
          shadow = false;
          font_scale = 0.9;
          capsule = false;

          start = [ "launcher" "workspaces" ];
          center = [ "media" "clock" "weather" ];
          end = [
            "tray" "divider-apps"
            "cpu" "temp" "ram" "network" "bluetooth"
            "volume" "battery" "recorder" "notifications"
            "divider-menu" "control-center"
          ];
        };
      };

      plugins = {
        enabled = [
          "noctalia/screen_recorder"
          "noctalia/wallhaven"
          "noctalia/translator"
        ];
        source = [{
          name = "official";
          kind = "path";
          location = "${inputs.noctalia-plugins}";
          enabled = true;
        }];
      };
      plugin_settings."noctalia/screen_recorder" = {
        frame_rate = 30;
        video_source = "portal";
        show_cursor = true;
        audio_source = "default_output";
        video_codec = "h264";
      };

      widget = {
        # Going through the CLI drops the click position, which keeps the panel centered.
        clock = {
          format = "{:%H:%M}";
          actions.left = "exec noctalia msg panel-toggle control-center calendar";
        };
        recorder.type = "noctalia/screen_recorder:recorder";
        tray.colorize_icons = false;

        divider-apps = {
          type = "text";
          text = "│";
          color = "outline_variant";
          hover_highlight = false;
          show_tooltip = false;
        };
        divider-menu = {
          type = "text";
          text = "│";
          color = "outline_variant";
          hover_highlight = false;
          show_tooltip = false;
        };
        control-center = {
          glyph = "dots-vertical";
          actions = {
            left = "panel-toggle control-center";
            right = "settings-toggle";
            middle = "panel-toggle wallpaper";
          };
        };
        media = {
          hide_when_no_media = true;
          actions.left = "exec noctalia msg panel-toggle control-center media";
        };
        weather = {
          show_condition = false;
          show_temperature = true;
          peek = true;
          actions.left = "exec noctalia msg panel-toggle control-center weather";
        };
        workspaces = {
          style = "minimal";
          show_labels = true;
          label_source = "id";
          hide_when_empty = false;
          focused_color = "primary";
          occupied_color = "on_surface";
          empty_color = "on_surface_variant";
          change_color_on_hover = false;
        };
        cpu = { type = "sysmon"; stat = "cpu_usage"; peek = true; };
        temp = { type = "sysmon"; stat = "cpu_temp"; peek = true; };
        ram = { type = "sysmon"; stat = "ram_used"; peek = true; };
        network.peek = true;
        volume.peek = true;
        battery.peek = true;
      };

      control_center.shortcuts = [
        { type = "wifi"; }
        { type = "bluetooth"; }
        { type = "caffeine"; }
        { type = "nightlight"; }
        { type = "wallpaper"; }
        { type = "power_profile"; }
      ];

      dock = {
        enabled = true;
        position = "bottom";
        active_monitor_only = false;
        pinned = [ "dev.noctalia.luciole" "firefox" "kitty" ];
        show_running = true;

        auto_hide = false;
        smart_auto_hide = true;
        auto_hide_reveal_delay_ms = 100;
        reserve_space = false;
        layer = "overlay";

        icon_size = 28;
        main_axis_padding = 8;
        cross_axis_padding = 5;
        item_spacing = 6;
        margin_edge = 6;
        background_opacity = 0.86;
        compositor_blur = true;
        border_width = 0.0;
        radius = 12;
        radius_top_left = 12;
        radius_top_right = 12;
        radius_bottom_left = 12;
        radius_bottom_right = 12;
        concave_edge_corners = false;
        shadow = false;

        colorize_icons = false;
        icon_saturation = 1.0;
        active_scale = 1.0;
        inactive_scale = 1.0;
        active_opacity = 1.0;
        inactive_opacity = 0.85;
        magnification = true;
        magnification_scale = 1.1;
        show_dots = true;
        show_instance_count = true;
        launcher_position = "none";
      };

      location = {
        auto_locate = false;
        address = "Joinville, Santa Catarina, Brasil";
      };

      idle.behavior = {
        lock = { action = "lock"; timeout = 600; enabled = false; };
        screen-off = { action = "screen_off"; timeout = 660; enabled = false; };
      };
    };

  environment.etc."xdg/kitty/kitty.conf".text = ''
    shell ${pkgs.zsh}/bin/zsh
    shell_integration enabled
    confirm_os_window_close -1 count-background

    font_family JetBrainsMono Nerd Font
    font_size 12
    background #191a1c
    foreground #e2e4e7
    cursor #82b4f8
    selection_background #303e50
    selection_foreground #e2e4e7
    background_opacity 0.92
    window_padding_width 12
    cursor_shape beam
    color0 #131416
    color1 #ef8585
    color2 #a6c49c
    color3 #e0bb80
    color4 #82b4f8
    color5 #b4b7c1
    color6 #9bc7ff
    color7 #a3a8af
    color8 #3b3e44
    color9 #ef8585
    color10 #a6c49c
    color11 #e0bb80
    color12 #82b4f8
    color13 #b4b7c1
    color14 #9bc7ff
    color15 #e2e4e7
  '';

  system.stateVersion = "26.11";
}
