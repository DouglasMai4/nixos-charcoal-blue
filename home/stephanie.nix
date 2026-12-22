{ pkgs, ... }:

{
  imports = [ ./desktop.nix ];

  home.username = "stephanie";
  home.homeDirectory = "/home/stephanie";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    google-chrome
    zapfast
  ];

  programs.zsh.enable = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "google-chrome.desktop";
      "application/xhtml+xml" = "google-chrome.desktop";
      "application/pdf" = "google-chrome.desktop";
      "x-scheme-handler/http" = "google-chrome.desktop";
      "x-scheme-handler/https" = "google-chrome.desktop";
    };
  };

  xdg.configFile."noctalia/dock.toml".source =
    (pkgs.formats.toml {}).generate "noctalia-dock.toml" {
      dock.pinned = [
        "google-chrome"
        "zapfast"
        "onlyoffice-desktopeditors"
        "dev.noctalia.luciole"
      ];
    };

  # Greeter sync requires administrator authentication for this account.
  xdg.configFile."noctalia/greeter.toml".text = ''
    [shell.greeter_sync]
    auto_sync = false
  '';
}
