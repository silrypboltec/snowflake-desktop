{ lib, ... }:
{
  # Scripts: files/config/mpv/scripts (linked in files.nix)
  programs.mpv = {
    enable = true;
    config = {
      volume = 50;
      force-window = true;
      "autofit-larger" = "75%x75%";
      "image-display-duration" = "inf";
      "hr-seek" = true;
      "loop-playlist" = "inf";
      "loop-file" = "inf";
    };
    bindings = {
      n = "playlist-next";
      p = "playlist-prev";
      "Shift+Enter" = "playlist-next";
      PGDWN = "playlist-next";
      PGUP = "playlist-prev";
      "Shift+p" = "show-text $\{playlist\}";
      UP = "add volume 5";
      DOWN = "add volume -5";
      WHEEL_UP = "add volume 5";
      WHEEL_DOWN = "add volume -5";
      WHEEL_LEFT = "playlist-prev";
      WHEEL_RIGHT = "playlist-next";
      "Shift+WHEEL_UP" = "add volume 1";
      "Shift+WHEEL_DOWN" = "add volume -1";
      d = "set volume 50";
      RIGHT = "seek 5";
      LEFT = "seek -5";
      "Shift+RIGHT" = "seek 1";
      "Shift+LEFT" = "seek -1";
      "Ctrl+RIGHT" = "add speed 0.1";
      "Ctrl+LEFT" = "add speed -0.1";
      "]" = "add audio-delay 0.100";
      "[" = "add audio-delay -0.100";
      r = "no-osd cycle video-rotate 90";
      R = "no-osd cycle video-rotate -90";
      q = "quit";
      "+" = "add video-zoom 0.1";
      "_" = "add video-zoom -0.1";
      "=" = "set video-zoom 0";
      "," = "frame-back-step";
      "." = "frame-step";
      "META+LEFT" = "add video-pan-x 0.1";
      "META+RIGHT" = "add video-pan-x -0.1";
      "META+UP" = "add video-pan-y 0.1";
      "META+DOWN" = "add video-pan-y -0.1";
    };
  };

  programs.alacritty = {
    enable = true;
    settings = {
      general.live_config_reload = true;
      font = lib.mkForce {
        offset = {
          x = 0;
          y = 0;
        };
        normal = {
          family = "DejaVu Sans Mono";
          style = "Regular";
        };
        size = 14;
      };
      cursor.style = {
        shape = "Beam";
        blinking = "Off";
      };
      window.padding = {
        x = 5;
        y = 5;
      };
    };
  };

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };

  programs.keepassxc.enable = true;

  programs.spotify-player = {
    enable = true;
    settings = {
      theme = lib.mkForce "JungleVibrant";
    };
    themes = [
      {
        name = "JungleVibrant";
        palette = {
          black = "#0a0a05";
          red = "#F04535";
          green = "#4CBF5A";
          yellow = "#D4921A";
          blue = "#78BADC";
          magenta = "#C23FAD";
          cyan = "#8ABEB7";
          white = "#f5e8d5";
          bright_black = "#8a7a6e";
          bright_red = "#FF6040";
          bright_green = "#4CBF5A";
          bright_yellow = "#D4921A";
          bright_blue = "#78BADC";
          bright_magenta = "#C23FAD";
          bright_cyan = "#8ABEB7";
          bright_white = "#f5e8d5";
        };
        component_style = {
          block_title = {
            fg = "#78BADC";
            modifiers = [ "Bold" ];
          };
          border = {
            fg = "#8a7a6e";
          };
          playback_status = {
            fg = "#4CBF5A";
            modifiers = [ "Bold" ];
          };
          playback_track = {
            fg = "#f5e8d5";
            modifiers = [ "Bold" ];
          };
          playback_artists = {
            fg = "#78BADC";
          };
          playback_album = {
            fg = "#D4921A";
          };
          selection = {
            fg = "#0a0a05";
            bg = "#4CBF5A";
            modifiers = [ "Bold" ];
          };
          header = {
            fg = "#C23FAD";
          };
        };
      }
    ];
  };

  programs.ncmpcpp = {
    enable = false;
    mpdMusicDir = "/mnt/Files/Music";
    settings = {
      ncmpcpp_directory = "~/.local/share/ncmpcpp";
    };
  };

  xdg = {
    desktopEntries = {
      "nixmacs" = {
        name = "NixMacs";
        exec = "nixmacs %U";
        terminal = false;
        categories = [
          "Development"
          "TextEditor"
        ];
        mimeType = [ "text/plain" ];
      };
      "nixmacs-wayland" = {
        name = "NixMacs Wayland";
        exec = "nixmacs-wayland %U";
        terminal = false;
        categories = [
          "Development"
          "TextEditor"
        ];
        mimeType = [ "text/plain" ];
      };
      "kittycat" = {
        name = "KittyCat";
        genericName = "Terminal";
        exec = "kitty o font_family=TempleOS -o font_size=8 %U";
        terminal = false;
        categories = [
          "System"
          "TerminalEmulator"
        ];
        type = "Application";
      };
      "kitty" = {
        name = "Kitty";
        genericName = "Terminal";
        exec = "kitty %U";
        terminal = false;
        categories = [
          "System"
          "TerminalEmulator"
        ];
        type = "Application";
      };
    };
    terminal-exec = {
      enable = true;
      settings = {
        default = [ "kitty.desktop" ];
      };
    };
  };
}
