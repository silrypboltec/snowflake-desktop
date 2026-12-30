{ pkgs, ... }:
let
  wmPotify = pkgs.fetchFromGitHub {
    owner = "Ingan121";
    repo = "WMPotify";
    rev = "d9492c7b55a2db21c2ef9f3643e2c00e370babd4";
    hash = "sha256-w3RTNiFLcWxADaqjlUy8sXKP92qtgmhovglZDAdA278=";
  };
in
{
  programs = {
    ydotool = {
      enable = true;
      group = "ydotool";
    };
    git = {
      enable = true;
      config.safe.directory = "/etc/nixos";
    };
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
    appimage = {
      enable = true;
      binfmt = true;
    };
    firefox.enable = true;
    kdeconnect.enable = true;
    less.enable = true;
    fzf.fuzzyCompletion = true;

    thunar = {
      enable = true;
      plugins = with pkgs.xfce; [
        thunar-media-tags-plugin
        thunar-archive-plugin
        thunar-volman
      ];
    };
    xfconf.enable = true; # saves Thunar settings

    gamemode.enable = true;
    gamescope.enable = true;
    steam = {
      enable = true;
      package = pkgs.millennium-steam.override {
        extraPkgs =
          pkgs: with pkgs; [
            gamemode
            libxi
            libxcursor
            libxinerama
            libxscrnsaver
            libpulseaudio
            libvorbis
            libkrb5
            keyutils
            at-spi2-atk
            libpng
          ];
      };
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
        nur.repos.vladexa.proton-cachyos
      ];
      protontricks.enable = true;
    };

    spicetify = {
      enable = true;
      theme = {
        name = "WMPotify";
        src = "${wmPotify}/theme/dist";
        appendName = false;
        injectCss = true;
        replaceColors = true;
        overwriteAssets = true;
        sidebarConfig = true;
      };
      enabledExtensions = [
        {
          name = "theme.js";
          src = "${wmPotify}/theme/dist";
        }
      ];
      enabledCustomApps = [
        {
          name = "wmpvis";
          src = "${wmPotify}/CustomApps/wmpvis/dist";
        }
      ];
    };
  };
  hardware.steam-hardware.enable = true;
  environment.sessionVariables.STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
  services = {
    gvfs.enable = true; # Thunar: trash and mounts
    tumbler.enable = true; # Thunar: thumbnails
  };
}
