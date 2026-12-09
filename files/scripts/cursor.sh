#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl zenity bash tmux

if zenity --question \
          --title="Variant" \
          --text="Start with Urbit MCP?" \
          --ok-label="Yes (Urbit)" \
          --cancel-label="No"
then
    # Start sovbus in a background tmux session
    tmux new-session -d -s urbit-sovbus "sovbus --http-port 8080 --loom 33 --snap-time 25 /home/puppy/Urbit/silryp-boltec"
    
    # Wait 10 seconds for sovbus to start, notifying the user
    zenity --info \
           --title="Starting Urbit" \
           --text="Waiting 10 seconds for sovbus to start..." \
           --timeout=10 \
           --no-wrap &
    
    sleep 10
    
    export URBIT_COOKIE=$(curl \
                              -i http://localhost:8080/~/login \
                              -X POST \
                              -d "password=bissem-wicdun-hocfed-sibbec" 2>/dev/null 1>&2 \
                              | grep "set-cookie" \
                              | awk '{print $2}' \
                              | sed 's/;//g')
fi

NIXPKGS_ALLOW_UNFREE=1 nix run --impure github:NixOS/nixpkgs/nixos-unstable#code-cursor
