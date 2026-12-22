{ config, lib, pkgs, ... }:

{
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
    ../theme/Charcoal-Blue.json;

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
    lib.mkIf (builtins.pathExists ../assets/wallpaper.jpg) {
      text = ''
        [wallpaper]
        enabled = true
        default.path = "${../assets/wallpaper.jpg}"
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
