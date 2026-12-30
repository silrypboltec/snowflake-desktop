# Display manager, Wayland compositors and X11 window managers.
{ lib, pkgs, ... }:
let
  sddmBackground = pkgs.stdenvNoCC.mkDerivation {
    name = "sddmBackground";
    src = ../../files/pictures/wallpapers/MoriCalliope/06.png;
    dontUnpack = true;
    installPhase = ''
      cp $src $out
    '';
  };
in
{
  programs = {
    niri = {
      enable = true;
    };
    xwayland = {
      enable = true;
    };
    ssh = {
      askPassword = lib.mkForce "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
    };
  };
  qt.style = "adwaita-dark";
  services = {
    desktopManager = {
      gnome = {
        enable = true;
      };
      plasma6 = {
        enable = true;
      };
    };
    displayManager = {
      gdm = {
        enable = false;
      };
      sddm = {
        enable = false;
        wayland.enable = false;
        autoNumlock = true;
      };
      defaultSession = "none+xmonad";
    };
  };
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "colemak";
    };
    windowManager = {
      xmonad = {
        enable = true;
        enableContribAndExtras = true;
      };
      awesome = {
        enable = true;
        luaModules = with pkgs.luaPackages; [
          luarocks
          luadbi-mysql
          awesome-wm-widgets
        ];
      };
      i3 = {
        enable = true;
        package = pkgs.i3-rounded;
        extraPackages = with pkgs; [
          dmenu
          i3status
          i3blocks
          autotiling
          polybarFull
          picom
          betterlockscreen
          dunst
          libnotify
          eww
        ];
      };
    };
  };
  environment.systemPackages = [
    (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      background = "${sddmBackground}"
      DisplayServer=wayland
      DefaultSession=none+xmonad.desktop
      GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell
      HaltCommand=/run/current-system/systemd/bin/systemctl poweroff
      RebootCommand=/run/current-system/systemd/bin/systemctl reboot
      InputMethod=
      Numlock=none

      [Theme]
      Current=breeze
      CursorSize=24
      FacesDir=/run/current-system/sw/share/sddm/faces
      ThemeDir=/run/current-system/sw/share/sddm/themes

      [Users]
      HideShells=/run/current-system/sw/bin/nologin
      HideUsers=nixbld1,nixbld10,nixbld11,nixbld12,nixbld13,nixbld14,nixbld15,nixbld16,nixbld17,nixbld18,nixbld19,nixbld2,nixbld20,nixbld21,nixbld22,nixbld23,nixbld24,nixbld25,nixbld26,nixbld27,nixbld28,nixbld29,nixbld3,nixbld30,nixbld31,nixbld32,nixbld4,nixbld5,nixbld6,nixbld7,nixbld8,nixbld9,glenda
      MaximumUid=30000
    '')
  ];
}
