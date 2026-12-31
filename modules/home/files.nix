# Links everything under ../../files into $HOME.
{ lib, ... }:
let
  files = ../../files;
  scripts = files + "/scripts";
  pictures = files + "/pictures";

  # link "<target dir>" <source dir> [ names ]  ->  home.file entries
  link =
    target: dir: names:
    lib.genAttrs' names (n: lib.nameValuePair "${target}/${n}" { source = dir + "/${n}"; });
  # Same, for every file in the source directory.
  linkAll =
    target: dir: link target dir (lib.remove "README.md" (builtins.attrNames (builtins.readDir dir)));
  # Same, for { "<target>" = "<path in files/>"; }, when the names differ.
  rename = lib.mapAttrs (_: from: { source = files + "/${from}"; });
  # Marks the linked files as executable.
  exec = lib.mapAttrs (_: v: v // { executable = true; });

  config = link ".config" (files + "/config");
in
{
  home.file =
    config [
      "feh/keys"
      "eww/eww.yuck"
      "eww/eww.scss"
      "eww/images/clock.png"
      "eww/images/filian.gif"
      "gtk-3.0/bookmarks"
      "Thunar/uca.xml"
      "Thunar/scripts/convertImages.sh"
      "picom/v3.conf"
      "wofi/config"
      "wofi/style.css"
      "wofi/redstyle.css"
      "wofi/guixstyle.css"
      "mpv/fonts/fluent-system-icons.ttf"
      "waybar/config.jsonc"
      "waybar/style.css"
      "waybar/guix.css"
      "waybar/jungle.css"
      "waybar/layout.jsonc"
      "fastfetch/config.jsonc"
      "kitty/themes/moriColorscheme.conf"
      "kitty/themes/fuwamocoColorscheme.conf"
      "kitty/themes/marnieColorscheme.conf"
      "kitty/themes/guixColorscheme.conf"
      "kitty/themes/jungleVibrantColorscheme.conf"
      "kitty/themes/jungleColorscheme.conf"
      "btop/btop.conf"
      "btop/themes/rumda.theme"
      "hyprlock/hyprlock.conf"
      "hyprlock/hyprlock.png"
      "hyprlock/songdetail.sh"
      "hyprlock/vivek.jpg"
      "zathura/zathurarc"
      "rofi/themes/mori/background.png"
      "rofi/themes/mori/theme.rasi"
      "rofi/themes/rumda/fonts.rasi"
      "rofi/themes/rumda/config.rasi"
      "rofi/themes/rumda/colors.rasi"
      "rofi/themes/squared/squared-nord.rasi"
      "rofi/themes/squared/squared-loji.rasi"
      "rofi/sounds/click.wav"
      "rofi/sounds/click.ogg"
      "rofi/config.rasi"
      "yazi/Gruvbox-Dark.tmTheme"
      "yazi/theme.toml"
      "dunst/dunstrc"
    ]
    // linkAll ".config/mpv/scripts" (files + "/config/mpv/scripts")
    # Shell functions, sourced by zsh (see files/config/zsh/shellInit.zsh)
    // link ".shell-autoload-functions/funcs" scripts [
      "android.sh"
      "backupNixOSConfig.sh"
      "buildnix.sh"
      "cartom.sh"
      "comfyui.sh"
      "convertToPdf.sh"
      "crypt.sh"
      "disks.sh"
      "edit.sh"
      "eww.sh"
      "extract.sh"
      "ff.sh"
      "fkill.sh"
      "gamemode.sh"
      "general-stuff.sh"
      "generators.sh"
      "git-helper.sh"
      "guix-manager-helper.sh"
      "hashurl.sh"
      "help.sh"
      "keymon.sh"
      "lash.sh"
      "mp3.sh"
      "mp4.sh"
      "netRoute.sh"
      "nix-get-store-path.sh"
      "nix-shell-prebuilds.sh"
      "nix-stuff.sh"
      "nixclean.sh"
      "nixgens.sh"
      "nixgethash.sh"
      "ollama-find-modelfile.sh"
      "play.sh"
      "ports.sh"
      "preexec.sh"
      "restartPortals.sh"
      "serve.sh"
      "tauonCopyConfig.sh"
      "toggle-zen-transparency.sh"
      "translate.sh"
      "upload.sh"
      "vlc.sh"
      "xmonadsync.sh"
      "unshell.sh"
    ]
    # Standalone scripts
    // exec (
      link ".scripts" scripts [
        "eraseAll.sh"
        "flameshotCopyToClip.sh"
        "gameLauncher.sh"
        "gfetch-linux-compat.rc"
        "hyprpickerScript.sh"
        "ibusPicker.sh"
        "imgshow.sh"
        "mango-exit.sh"
        "modellist.sh"
        "naitreHUDBackup.sh"
        "nixmacs-wayland-run.sh"
        "polybar-date-toggle.sh"
        "polybar.sh"
        "record.sh"
        "runRio.sh"
        "tagmp3.sh"
        "toggleBars.sh"
        "viewScreenshot.sh"
        "vlckeys.sh"
        "waybar.sh"
        "mulstat.sh"
      ]
    )
    // link ".scripts" scripts [
      "ncdu.nix"
      "screenkey.nix"
    ]
    # Files whose target name differs from the stored name
    // rename {
      ".anvil/style.js" = "config/anvil/style.js";
      ".config/environment.d/nvidia.conf" = "config/nvidia/nvidia.conf";
      ".config/fastfetch/images/gigi.png" = "config/fastfetch/gigi.png";
      ".config/fastfetch/images/grokfetch.png" = "config/fastfetch/grokfetch.png";
      ".config/fastfetch/images/mori01.png" = "config/fastfetch/mori01.png";
      ".config/fastfetch/images/mori02.png" = "config/fastfetch/mori02.png";
      ".config/fastfetch/images/numi01.png" = "config/fastfetch/numi01.png";
      ".config/hyprlock/Fonts/JetBrains/JetBrains Mono Nerd.ttf" =
        "config/hyprlock/Fonts/JetBrains/JetBrains_Mono_Nerd.ttf";
      ".config/hyprlock/Fonts/SF Pro Display/SF Pro Display Bold.otf" =
        "config/hyprlock/Fonts/SF_Pro_Display/SF_Pro_Display_Bold.otf";
      ".config/hyprlock/Fonts/SF Pro Display/SF Pro Display Regular.otf" =
        "config/hyprlock/Fonts/SF_Pro_Display/SF_Pro_Display_Regular.otf";
      ".config/mpv/fonts/Netflix Sans Bold.otf" = "config/mpv/fonts/Netflix_Sans_Bold.otf";
      ".config/mpv/fonts/Netflix Sans Light.otf" = "config/mpv/fonts/Netflix_Sans_Light.otf";
      ".config/mpv/fonts/Netflix Sans Medium.otf" = "config/mpv/fonts/Netflix_Sans_Medium.otf";
      ".config/nix-search-tv/config.json" = "config/television/config.json";
      ".config/nix-search-tv/config.toml" = "config/television/config.toml";
      ".config/picom/picom.conf" = "config/picom/v4.conf";
      ".config/television/cable/nix.toml" = "config/television/nix.toml";
      ".kateShortcuts/LibrePup.shortcuts" = "config/kate/LibrePup.shortcuts";
      ".my-input-remappings/xbindkeys/global" = "config/xbindkeys/bindings";
      ".my-input-remappings/xmodmap/global" = "config/xmodmap/global";
      ".nvidia-settings-rc" = "config/nvidia/dot.nvidia-settings-rc";
      ".shell-autoload-functions/comps/_g" = "completions/_g";
      "Pictures/Wallpapers/Unsorted/femtanyl.png" = "pictures/wallpapers/Unsorted/femtanyl_wallpaper.png";
    }
    // exec (rename {
      ".config/kitty/scripts/emacsPager.sh" = "config/kitty/scripts/emacsPager.sh";
      ".config/make/config" = "config/mako/config";
      ".config/rofi/scripts/runEntry.sh" = "config/rofi/scripts/runEntry.sh";
      ".scripts/animescript.sh" = "scripts/animescript";
      ".scripts/disableWaylandScreensaver.sh" = "scripts/disableScreensaverWayland.sh";
      ".scripts/enableWaylandScreensaver.sh" = "scripts/enableScreensaverWayland.sh";
      ".trayicon-scripts/wayPaper.sh" = "scripts/tooltips/wayPaper.sh";
    })
    # Avatars and wallpapers, whole folders
    // lib.concatMapAttrs (target: dir: linkAll "Pictures/${target}" (pictures + "/${dir}")) {
      "Avatars/Loji" = "avatars/Loji";
      "Avatars/Shondo" = "avatars/Shondo";
      "Avatars/FUWAMOCO" = "avatars/FUWAMOCO";
      "Avatars/Nemu Manaka" = "avatars/NemuManaka";
      "Avatars/el_XoX" = "avatars/el_XoX";
      "Avatars/Akuma Nihmune" = "avatars/AkumaNihmune";
      "Avatars/Ironmouse" = "avatars/Ironmouse";
      "Avatars/Projekt Melody" = "avatars/ProjektMelody";
      "Avatars/Froot Apricot" = "avatars/FrootApricot";
      "Wallpapers/Grok Ani" = "wallpapers/GrokAni";
      "Wallpapers/Nyara" = "wallpapers/Nyara";
      "Wallpapers/Shondo" = "wallpapers/Shondo";
      "Wallpapers/Rin Penrose" = "wallpapers/RinPenrose";
      "Wallpapers/Projekt Melody" = "wallpapers/ProjektMelody";
      "Wallpapers/Mori Calliope" = "wallpapers/MoriCalliope";
      "Wallpapers/Filian" = "wallpapers/Filian";
      "Wallpapers/Gigi Murin" = "wallpapers/GigiMurin";
      "Wallpapers/Demeniski" = "wallpapers/Demenishki";
      "Wallpapers/FUWAMOCO" = "wallpapers/FUWAMOCO";
      "Wallpapers/Froot Apricot" = "wallpapers/FrootApricot";
      "Wallpapers/Ironmouse" = "wallpapers/Ironmouse";
    }
    # Pictures, selected files only
    // link "Pictures/Avatars/Camila" (pictures + "/avatars/Camila") [
      "01.jpg"
      "02.jpg"
    ]
    // link "Pictures/Wallpapers/Loji" (pictures + "/wallpapers/Loji") [
      "01.png"
      "02.jpg"
      "03.jpg"
      "04.png"
      "05.png"
    ]
    // link "Pictures/Wallpapers/Camila" (pictures + "/wallpapers/Camila") [
      "01.png"
      "02.jpg"
      "03.jpg"
      "04.jpg"
      "05.png"
      "06.jpg"
    ]
    // link "Pictures/Wallpapers/Akuma Nihmune" (pictures + "/wallpapers/AkumaNihmune") [
      "01.png"
      "02.jpg"
      "03.jpg"
      "04.jpg"
    ]
    // link "Pictures/Wallpapers/el_XoX" (pictures + "/wallpapers/el_XoX") [
      "01.jpg"
      "02.jpg"
      "03.jpg"
      "04.jpg"
      "05.jpg"
    ]
    // link "Pictures/Wallpapers/Unsorted" (pictures + "/wallpapers/Unsorted") [
      "dangeroooous_jungle_wp.png"
      "guix_wp_01.png"
      "guix_wp_01.svg"
      "guix_wp_02.png"
      "guix_wp_02.svg"
      "helltakerStare.jpg"
      "lainGruvbox.jpg"
      "makima.jpg"
      "marnieGruvbox.png"
      "nixosAnime.png"
    ]
    // link "Pictures/Icons" (pictures + "/icons") [
      "error.png"
      "etterna.ico"
      "no.png"
      "notitg.png"
      "osu.png"
      "quaver.ico"
      "sdvx.png"
      "waypaper.svg"
      "xmonad_logo.png"
      "yes.png"
    ];
}
