# Home-Manager config for puppy. Raw config files live in ../../files and are linked by ./files.nix.
{ lib, ... }:
let
  config = "/etc/nixos/files/config";
  activate = lib.hm.dag.entryAfter [ "writeBoundary" ];
in
{
  imports = [
    ./desktops.nix
    ./editors.nix
    ./theme.nix
    ./programs.nix
    ./files.nix
  ];

  home = {
    username = "puppy";
    homeDirectory = "/home/puppy";
    stateVersion = "25.05";
    sessionVariables.XDG_DATA_DIRS = "$HOME/.guix-profile/share:$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share:$HOME/.local/share:$XDG_DATA_DIRS";

    # Configs that stay editable without a rebuild: symlinked to (or seeded from) /etc/nixos.
    activation = {
      createXMonadSymLink = activate ''
        $DRY_RUN_CMD mkdir -p "$HOME/.xmonad"
        $DRY_RUN_CMD ln -sfn "${config}/xmonad/lib" "$HOME/.xmonad/lib"
        $DRY_RUN_CMD ln -sfn "${config}/xmonad/xmonad.hs" "$HOME/.xmonad/xmonad.hs"
      '';
      createPodManStorageConfigSymLink = activate ''
        $DRY_RUN_CMD mkdir -p "$HOME/.config/containers"
        $DRY_RUN_CMD ln -sfn "${config}/containers/storage.conf" "$HOME/.config/containers/storage.conf"
      '';
      createKittyConfigSymLink = activate ''
        $DRY_RUN_CMD mkdir -p "$HOME/.config/kitty"
        $DRY_RUN_CMD ln -sfn "${config}/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
      '';
      createKeePassXcConfigSymLink = activate ''
        $DRY_RUN_CMD mkdir -p "$HOME/.config/keepassxc"
        if [ ! -f "$HOME/.config/keepassxc/keepassxc.ini" ]; then
          $DRY_RUN_CMD cp "${config}/keepassxc/keepassxc.ini" "$HOME/.config/keepassxc/keepassxc.ini"
        fi
      '';
      createPicomUserConfFile = activate ''
        $DRY_RUN_CMD mkdir -p "$HOME/.config/picom"
        if [ ! -f "$HOME/.config/picom/user.conf" ]; then
          $DRY_RUN_CMD touch "$HOME/.config/picom/user.conf"
        fi
      '';
      createNiriConfigAndBinsSymlink = activate ''
        $DRY_RUN_CMD mkdir -p "$HOME/.config/niri"
        if [ ! -f "$HOME/.config/niri/config.kdl" ]; then
          $DRY_RUN_CMD ln -sfn "${config}/niri/config.kdl" "$HOME/.config/niri/config.kdl"
        fi
        if [ ! -d "$HOME/.config/niri/bin" ]; then
          $DRY_RUN_CMD ln -sfn "${config}/niri/bin" "$HOME/.config/niri/bin"
        fi
      '';
    };
  };
}
