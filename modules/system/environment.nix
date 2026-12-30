{ inputs, pkgs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  emacs-wayland = pkgs.writeShellScriptBin "emacs-wayland" ''
    exec ${pkgs.emacs.override { withPgtk = true; }}/bin/emacs "$@"
  '';
  emacs-x11 = pkgs.writeShellScriptBin "emacs-x11" ''
    exec ${pkgs.emacs}/bin/emacs "$@"
  '';
in
{
  environment.variables = {
    EDITOR = "nixmacs";
    VISUAL = "nixmacs";
    PAGER = "less";
    TERMINAL = "kitty";
    NIXPKGS_ALLOW_WARN = 1;
    HISTSIZE = 5000;
    HISTFILESIZE = 10000;
    HISTCONTROL = "ignoredups:erasedups";
    XKB_DEFAULT_LAYOUT = "us";
    XKB_DEFAULT_VARIANT = "colemak";
  };
  environment.interactiveShellInit = ''
    unset EMACSLOADPATH
  '';
  environment.extraInit = ''
    unset EMACSLOADPATH
    if [ "$USER" = "root" ]; then
      export PATH=/root/.nix-profile/bin:$PATH
    fi
  '';
  environment.systemPackages = [
    emacs-wayland
    emacs-x11
    inputs.nix-alien.packages.${system}.nix-alien
    inputs.jonabron.packages.${system}.epdfinfo
    inputs.jonabron.packages.${system}.osu-lazer-appimage
  ]
  ++ (with pkgs; [
    libsecret
    pkg-config
    ibus-engines.uniemoji
    ibus-with-plugins
    ibus-theme-tools
    direnv
    eza
    bat
    zoxide
    rsync
    nickel
    vim
    wget
    irssi
    home-manager
    libelf
    gnumake
    gcc
  ]);
  xdg = {
    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
        xdg-desktop-portal-wlr
        xdg-desktop-portal-gnome
      ];
      config = {
        common = {
          default = [ "gnome" ];
        };
        niri = {
          default = [
            "gnome"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
        };
      };
    };
    mime = {
      enable = true;
      defaultApplications =
        let
          set =
            app: types:
            builtins.listToAttrs (
              map (t: {
                name = t;
                value = app;
              }) types
            );
        in
        set "fehWrapped.desktop" [
          "image/png"
          "image/jpeg"
          "image/jpg"
          "image/webp"
          "image/avif"
          "image/svg+xml"
        ]
        // set "mpv.desktop" [
          "image/gif"
          "video/mp4"
          "video/webm"
          "video/mkv"
          "video/mov"
          "video/mpeg"
          "video/mpg"
          "audio/aac"
          "audio/mp4"
          "audio/mpeg"
          "audio/mpegurl"
          "audio/ogg"
          "audio/vorbis"
          "audio/x-flac"
          "audio/x-mp3"
          "audio/x-mpegurl"
          "audio/x-ms-wma"
          "audio/x-wav"
        ]
        // set "microsoft-edge.desktop" [
          "text/html"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
          "application/x-mswinurl"
        ]
        // set "org.kde.kate.desktop" [
          "text/plain"
          "text/markdown"
          "application/json"
        ]
        // set "org.kde.ark.desktop" [
          "application/zip"
          "application/x-7z-compressed"
          "application/x-compressed-tar"
          "application/x-xz-compressed-tar"
          "application/x-tar"
          "application/x-rar"
          "application/vnd.rar"
          "application/gzip"
          "application/x-bzip2"
        ]
        // {
          "application/pdf" = "zathura.desktop";
          "inode/directory" = "thunar.desktop";
        };
    };
  };
}
