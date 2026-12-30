# snowflake

```
flake.nix                  inputs + nixosConfigurations.snowflake + homeConfigurations.{puppy,root}
hardware-configuration.nix generated, do not edit
modules/
  default.nix              flake-input NixOS modules + imports below
  packages.nix             overlays: pkgs.unstable, CachyOS kernel, Millennium, nixified-ai, Thunar
  home-manager.nix         HM glue (users.puppy = modules/home, users.root = modules/home/root.nix)
  system/                  boot (GRUB, kernel), hardware (tablet, mice, udev, CUPS), keyboard (keyd),
                           nvidia, desktop (WMs, sessions), fonts, locale (+ibus), networking, audio,
                           security, nix, environment (+xdg mime), ram, cpu, sleep, filesystem
  services/                guix, flatpak, snap, remote (ssh), anonymity (tor/i2pd/ygg),
                           virtualisation, ai, urbit
  programs/                shell (zsh/bash, aliases.nix), tmux, apps (steam, thunar, spicetify, ...)
  users/puppy.nix          user, groups, user packages (grouped)
  home/                    desktops, editors (nixmacs/nixvim), theme (gtk/GNOME), programs, files
  parked/                  complete modules that are not imported anywhere
files/                     raw config, scripts, wallpapers
  config/zsh, bash, tmux/extra.conf, nixvim/extra.lua, ...   (long inline strings)
```

Rebuild: `rebuild` (system), `home-rebuild` (standalone HM).

`files/` is also read at runtime from `/etc/nixos/files` (XMonad, Kitty, Niri, KeePassXC, several
scripts), so moving something there needs a search through `files/` and `modules/home/default.nix`.

## Parked modules

To use one, move it out of `modules/parked/` and add it to the `default.nix` next to it.

- System: `bluetooth`, `nvidia-laptop`, `oom` (earlyoom), `containerization` (empty)
- Services: `mopidy`, `mpd`, `nix-flatpak` (needs the nix-flatpak input)
- Programs: `aeroshell`, `obs`, `zen` (declarative Zen Browser)
- Users: `glenda` (Plan 9 user)
- Home: `home/{mango,naitre,plasma,direnv,speedify,librewolf}`

## Parked snippets (removed from the active config)

Rescue boot entry:

```nix
specialisation.rescue-mode.configuration = {
  system.nixos.tags = [ "rescue" ];
  boot.kernelParams = [ "systemd.unit=rescue.target" ];
};
```

Monitor layout and Window Maker:

```nix
services.xserver.windowManager.windowmaker.enable = true;
services.xserver.xrandrHeads = [
  {
    output = "DP-3";
    monitorConfig = ''
      Option "Mode" "1920x1080"
      Option "Rate" "144"
      Option "Primary" "true"
      Option "Position" "0 0"
    '';
  }
  {
    output = "HDMI-1";
    monitorConfig = ''
      Option "Mode" "1920x1080"
      Option "Rate" "60"
      Option "Position" "1920 0"
    '';
  }
];
```

Dank-Material-Shell, Vicinae and Noctalia:

```nix
programs.dank-material-shell = {
  enable = true;
  systemd = { enable = true; restartIfChanged = true; };
  quickshell.package = pkgs.unstable.quickshell;
  dgop.package = inputs.dgop.packages.${system}.default;
};
# Home-Manager
services.vicinae = {
  enable = true;
  systemd = { enable = true; autoStart = true; environment.USE_LAYER_SHELL = 1; };
};
programs.noctalia-shell = {
  enable = true;
  package = inputs.noctalia.packages.${system}.default;
};
```

Input-Remapper autoload:

```nix
systemd.user.services.input-remapper-autoload = {
  description = "Input-Remapper Autoload Service";
  wantedBy = [ "graphical-session.target" ];
  partOf = [ "graphical-session.target" ];
  serviceConfig = {
    Type = "oneshot";
    ExecStart = "${pkgs.input-remapper}/bin/input-remapper-control --config-dir ${config.users.users.puppy.home}/.my-input-remappings/tablet --command autoload";
  };
};
```

ZeroTier:

```nix
services.zerotierone = { enable = true; port = 9993; joinNetworks = [ "YOURIDHERE" ]; };
systemd.services.zerotierone.wantedBy = lib.mkForce [ ];
```

KeePassXC settings (Home-Manager):

```nix
programs.keepassxc.settings = {
  Browser.Enabled = true;
  Config = {
    AutoSaveAfterEveryChange = true; AutoReloadOnChange = true;
    AutoSaveOnExit = true; MinimizeAfterUnlock = true;
  };
  GUI = {
    AdvancedSettings = true; ApplicationTheme = "dark"; CompactMode = false;
    ShowTrayIcon = true; TrayIconAppearance = "colorful"; HidePasswords = true;
    MinimizeToTray = true; MinimizeOnClose = true;
  };
  PasswordGenerator = { Length = "43"; SpecialChars = false; };
  Security.NoConfirmMoveEntryToRecycleBin = false;
};
```

neu-nix (Hevel/Tohu, sessions in `modules/system/markdown/INFO_XORG.md`) and Stability Matrix:

```nix
# flake.nix inputs
stability-matrix-nix.url = "github:SmarakNayak/stability-matrix-nix";
neu-nix = { url = "github:ricardomaps/neu-nix"; inputs.nixpkgs.follows = "nixpkgs"; };
# users/puppy.nix
bundleNeu = with inputs.neu-nix.packages.${system}; [
  neuwld neuswc neumenu hevel swclock swiv mojito hst tohu
  (pkgs.callPackage "${inputs.neu-nix}/packages/hack/default.nix" {
    plan9port-wayland = pkgs.unstable.plan9port-wayland;
    neuwld = inputs.neu-nix.packages.${system}.neuwld;
  })
];
```

Flatpaks once listed but disabled: Hüma Browser, FireDragon, OperaGX (IDs in `services/flatpak.nix`).
Packages once listed but disabled:

- AI: `grok-cli`, `unstable.ollama-vulkan`, `unstable.mcp-nixos`, `unstable.agent-browser`
- DAWs: `zrythm`, `non`, `muse`
- VSTs: `yabridge`, `yabridgectl`, `oxefmsynth`, `bespokesynth-with-vst2`, `ninjas2`, `zam-plugins`,
  `vaporizer2`, `surge`, `lsp-plugins`
