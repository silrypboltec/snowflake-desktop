{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # Alternatives: modules/home/markdown/INFO_THEME.md
  cursor = {
    name = "AmigaOS Retro-Modern";
    package = inputs.jonabron.packages.${pkgs.stdenv.hostPlatform.system}.amigaos-retro-modern;
    size = 48;
  };
  # GNOME keybindings for workspaces 1 to 9.
  workspaceKeys =
    action: modifiers:
    builtins.listToAttrs (
      map (n: {
        name = "${action}-${toString n}";
        value = [ "${modifiers}${toString n}" ];
      }) (lib.range 1 9)
    );
in
{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = lib.mkForce "prefer-dark";
    };
  };

  home.pointerCursor = cursor // {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
  };

  programs.gnome-shell = {
    enable = true;
    extensions = map (package: { inherit package; }) (
      with pkgs.gnomeExtensions;
      [
        focus
        auto-move-windows
        moveclock
        hide-activities-button
        paperwm
        user-themes
      ]
    );
  };

  dconf.settings = {
    "org/gnome/shell" = {
      disable-user-extensions = false;
      enabled-extensions = [
        "focus@scaryrawr.github.io"
        "auto-move-windows@gnome-shell-extensions.gcampax.github.com"
        "blur-my-shell@aunetx"
        "Hide_Activities@shay.shayel.org"
        "moveclock@kuvaus.org"
        "paperwm@paperwm.github.com"
        "user-theme@gnome-shell-extensions.gcampax.github.com"
      ];
    };
    "org/gnome/desktop/wm/keybindings" = {
      close = [ "<Alt><Shift>q" ];
      toggle-fullscreen = [ "<Alt><Shift>t" ];
    }
    // workspaceKeys "move-to-workspace" "<Alt><Shift>"
    // workspaceKeys "switch-to-workspace" "<Alt>";
    "org/gnome/shell/keybindings" = {
      switch-to-application-1 = [ ];
      switch-to-application-2 = [ ];
      switch-to-application-3 = [ ];
      switch-to-application-4 = [ ];
      switch-to-application-5 = [ ];
    };
    "org/gnome/desktop/wm/preferences" = {
      mouse-button-modifier = "<Alt>";
      resize-with-right-button = true;
      focus-mode = "sloppy";
    };
    "org/gnome/settings-daemon/plugins/media-keys" = {
      screensaver = [ ];
    };
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
      binding = "<Alt><Shift>Return";
      command = "kitty";
      name = "term";
    };
    "org/gnome/mutter" = {
      edge-tiling = false;
    };
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  gtk = {
    enable = true;
    colorScheme = lib.mkForce "dark";
    theme = {
      name = lib.mkForce "WhiteSur-Dark";
      package = lib.mkForce pkgs.whitesur-gtk-theme;
    };
    iconTheme = {
      name = lib.mkForce "WhiteSur-dark";
      package = lib.mkForce pkgs.whitesur-icon-theme;
    };
    cursorTheme = cursor;
    gtk4 = {
      enable = true;
      colorScheme = lib.mkForce "dark";
      theme = {
        name = "Colloid-Dark";
        package = lib.mkForce pkgs.colloid-gtk-theme;
      };
    };
  };

  stylix = {
    enable = true;
    targets.firefox.enable = true;
    image = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/silrypboltec/hailstorm-laptop/refs/heads/main/files/pictures/Texhnolyze01.jpg";
      hash = "sha256-5Ds0JKnPGh8BPbCUlg6efEWqjKQXqMtCsg9EcAMgfYU=";
    };
    base16Scheme = ../../files/config/stylix/schemes/base16/naitre-dark.yaml;
    opacity = {
      terminal = 0.95;
      popups = 1.0;
    };
    fonts.sizes = {
      terminal = fontSize;
      applications = fontSize;
      desktop = fontSize;
      popups = fontSize;
    };
  };
}
