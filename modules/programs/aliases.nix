# Aliases for zsh and bash (`common` is shared by both).
let
  common = {
    # Basics
    cd = "z $@";
    cdi = "zi $@";
    q = "exit";
    ol = "sh -c 'ls $@'";
    ols = "sh -c 'ls $@'";
    ola = "sh -c 'ls -r -A $@'";
    l = "eza --icons $@";
    ls = "eza --icons $@";
    la = "eza --icons -l -r -A -T -L=1 $@";
    ll = "eza --icons -a $@";
    cls = "clear $@";
    # Nix Related
    garbage = "doas nix-collect-garbage -d $@";
    nss = "nix-search $@";
    no = "manix $@";
    nix-options = "manix $@";
    nixbuild = "echo 'Did you mean `buildnix`?'";
    repair = "doas nix-store --verify --repair $@";
    generations = "echo -e 'NixOS Generations:\n' && doas nix-env --list-generations --profile /nix/var/nix/profiles/system && echo -e '\nHome-Manager Generations:\n' && ls -l ~/.local/state/nix/profiles/ | grep home-manager";
    home-generations = "ls -l ~/.local/state/nix/profiles/ | grep home-manager $@";
    # Fetching
    fetch = "echo -e 'mf => Microfetch\npf => Pridefetch\nhf => Hyfetch\nff => Fastfetch'";
    hf = "hyfetch $@";
    pf = "pridefetch -f trans --width 11 $@";
    mf = "microfetch $@";
    ff = "fastfetch $@";
    gf = "fastfetch --pipe false --logo Guix | sed 's/NixOS 25.11 (Xantusia)/Guix System/g' $@";
    pef = "pfetch $@";
    of = "onefetch $@";
    distro = "cat /etc/*-release | grep 'PRETTY_NAME' | cut -c 13- | sed 's/\"//g'";
    lsbOsRelease = "lsb_release -sd $@";
    # Editing
    e = "nixmacs -nw $@";
    vim = "nixmacs -nw $@";
    # Extra
    ripgrep = "rg $@";
    oldgrep = "grep $@";
    cargorun = "RUSTFLAGS='-Awarnings' cargo run";
    fireswitch = "nix-shell -p firefox --run 'firefox -no-remote -ProfileManager' $@";
    # Zipping
    tarShow = "tar tvf $@";
    tarUnzip = "tar xvf $@";
    tarZip = "echo 'Arg1: Archive.tar.gz, Arg2: Full Path of the Folder';tar -czvf $@";
    zipCreate = "echo 'Arg1: Archive.zip, Arg2: Folder/';zip -r $@";
    # Applications
    bible = "kjv $@";
    explorer = "yazi $@";
    poke = "pokeget --hide-name $@";
    weather = "curl wttr.in/Berlin $@";
    wetter = "curl wttr.in/Berlin $@";
    htop = "btm --theme nord $@";
    iftop = "bandwhich $@";
    gc = "git clone $@";
    wp = "feh --bg-fill $@";
    forcekill = "kill -9 $@";
    size = "du -sh $@";
    analogcity = "ssh lowlife@45.79.250.220 $@";
    shreddy = "shred -z -u -v --iterations=1 $@";
    ipinfo = "curl ipinfo.io | jq .";
    torstatus = "doas systemctl status tor $@";
    cp = "rsync -ah --progress $1 $2";
    encryptunmount = "echo \"encryptunmount /mnt/Decrypted\";fusermount -u $1";
    encryptmount = "echo \"encryptmount /mnt/Encrypted /mnt/Decrypted\";encfs $1 $2";
    clock = "clock-rs --color red --hide-seconds --bold --fmt '%A, %d.%m.%Y'";
    cleanflatpak = "flatpak uninstall --unused";
    guix-garbage = "guix gc $@";
    guix-update = "guix pull && guix package --upgrade && guix gc $@";
    search = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history $@";
  };
in
{
  zsh = common // {
    # Basics
    tree = "eza --icons -T -L=1000 $@";
    # Nix Related
    home-rebuild = "home-manager switch --flake /etc/nixos#puppy $@";
    home-garbage = "home-manager expire-generations '-1 days'";
    rebuild-unsafe = "doas nixos-rebuild switch --option sandbox false --flake /etc/nixos#snowflake $@";
    ns = "cached-nix-shell --run zsh --keep NIXPKGS_ALLOW_UNFREE --keep NIXPKGS_ALLOW_INSECURE $@";
    ns2 = "nix-shell --run zsh $@";
    nis = "nix-search --details --max-results 3 --search \"$@\"";
    nix-generations = "doas nix-env -p /nix/var/nix/profiles/system --list-generations";
    # Fetching
    grokfetch = "fastfetch --logo-width 40 --logo-height 20 --logo-padding-left 0 --logo-padding-right 0 --logo ~/.config/fastfetch/images/grokfetch.png $@";
    deToSv = "trans de:sv '$@'";
    enToSv = "trans en:sv '$@'";
    svToDe = "trans sv:de '$@'";
    svToEn = "trans sv:en '$@'";
    # Editing
    ec = "nixmacs-client -c -nw $@";
    # Extra
    findstring = "grep -rni \"$@\" *";
    # Applications
    compressMp4To10MB = "ffmpeg -i $@ -b:v 1000k -c:a aac -b:a 128k resultingVideoCompressed.mp4";
    gamingmode = "gamemoderun mangohud $@";
    gamingmodeDevour = "devour gamemoderun mangohud $@";
    animescript = "$HOME/.scripts/animescript.sh $@";
    img = "$HOME/.scripts/imgshow.sh $@";
    pic = "timg $@ --center --title=\"%b\" --grid=4 -p k";
    kitten-img = "kitten icat --use-window-size 380,380,380,380 $@";
    i = "viewnior $@";
    restartXdgDesktopPortal = "pkill -f xdg-desktop-portal; systemctl --user restart xdg-desktop-portal; systemctl --user restart xdg-desktop-portal-gnome";
    xdg-desktop-portal-restart = "pkill -f xdg-desktop-portal; systemctl --user restart xdg-desktop-portal; systemctl --user restart xdg-desktop-portal-gnome";
    ctluu = "systemctl --user $@";
    ctl = "systemctl $@";
    findDuplicateImages = "findimagedupes -R -- . $@";
    find-duplicate-images = "findimagedupes -R -- . $@";
    picom-no-frame-pacing = "picom --backend glx  --no-frame-pacing $@";
    bat = "bat --style=plain --decorations=always --color=always --theme=base16 --pager=less --paging=auto --wrap=auto $@";
    feh = "fehWrapped $@";
    # feh = "feh --geometry --ignore-aspect --recursive --auto-zoom --zoom fill --scale-down --slideshow-delay '-1' --font 'SourceCode Pro for Powerline' --image-bg '#000000' --auto-reload $@";
    fpak-run = "flatpak run --share=network --socket=fallback-x11 --socket=x11 --nosocket=wayland $@";
    fpak-install = "flatpak install --user $@";
    forcekillname = "pkill -KILL -x $@";
    radminstart = "doas systemctl start zerotierone $@";
    zerotierstart = "doas systemctl start zerotierone $@";
    torstart = "doas systemctl start tor $@";
    radminstop = "doas systemctl stop zerotierone $@";
    zerotierstop = "doas systemctl stop zerotierone $@";
    torstop = "doas systemctl stop tor $@";
    radminstatus = "doas systemctl status zerotierone $@";
    zerotierstatus = "doas systemctl status zerotierone $@";
    pqiv = "pqiv --action='toggle_scale_mode(5)' --bind-key='p { goto_file_relative(-1) }' --bind-key='n { goto_file_relative(1) }' --bind-key='r { rotate_right() }' --bind-key='l { toggle_slideshow() }' --slideshow-interval=1 --hide-info-box --background-pattern=black --end-of-files-action=wrap-no-reshuffle $@";
    nonet = "unshare -n --map-current-user $@";
    zathura = "devour zathura $@";
    gimp = "devour gimp $@";
    krita = "devour krita $@";
    zen = "devour zen $@";
    firefox = "devour firefox $@";
    floorp = "devour floorp $@";
    nvidia-system-monitor-qt = "qnvsm $@";
    ardour = "devour ardour8 $@";
    ollamaExtra = "OLLAMA_MODELS=/extra/DotOllamaModels ollama serve";
    oser = "OLLAMA_MODELS=/mnt/AI/ollama/models OLLAMA_CONTEXT_LENGTH=81920 OLLAMA_FLASH_ATTENTION=1 OLLAMA_KV_CACHE_TYPE=q8_0 ollama serve $@";
    oserExtra = "OLLAMA_MODELS=/extra/Alpaca OLLAMA_CONTEXT_LENGTH=81920 OLLAMA_FLASH_ATTENTION=1 OLLAMA_KV_CACHE_TYPE=q8_0 ollama serve $@";
    ml = "$HOME/.scripts/modellist.sh";
    haskellCompile = "ghc -o Program Main.hs";
    v = "unshare -n --map-current-user vlc --loop --repeat $@";
  };
  bash = common // {
    # Nix Related
    rebuild = "doas nixos-rebuild switch --flake /etc/nixos#snowflake $@";
    ns = "nix-shell --run zsh $@";
    nix-generations = "doas nix-env --list-generations --profile /nix/var/nix/profiles/system $@";
    # Editing
    ec = "emacsclient -c -nw $@";
    # Extra
    lsfind = "find . -name '$@'";
    # Applications
    img = "kitten icat --use-window-size 380,380,380,380 $@";
    cat = "bat --style=plain --decorations=always --color=always --theme=base16 --pager=less --paging=auto --wrap=auto $@";
    tagmp3 = "$HOME/.scripts/tagmp3.sh $@";
  };
}
