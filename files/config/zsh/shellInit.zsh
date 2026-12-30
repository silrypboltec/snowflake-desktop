# Performance Enhancing Settings
DISABLE_AUTO_UPDATE="true"
DISABLE_MAGIC_FUNCTIONS="true"
DISABLE_COMPFIX="true"
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
ZSH_AUTOSUGGEST_USE_ASYNC=1

# Unset Guix Emacs Load-Path and the Default '9' Alias
unset -m EMACSLOADPATH
unalias -m 9

# Enable Auto-Correction/Suggestion
setopt CORRECT
SPROMPT='Unknown Command "%F{red}%R%f", did you mean "%F{green}%r%f"? (y/n) '

# Set Completions Path
fpath=(~/.shell-autoload-functions/comps $fpath)
autoload -Uz compinit
compinit

autoload -U select-word-style
select-word-style bash
bindkey '^W' backward-kill-word

export OLLAMA_MODELS=/mnt/AI/ollama/models
export OLLAMA_API_KEY=ollama-local
# export OLLAMA_CONTEXT_LENGTH=262144

# Source Auto-Load Functions
if [ -d "$HOME/.shell-autoload-functions" ]; then
  for script in "$HOME/.shell-autoload-functions/funcs"/*.sh; do
    [ -f "$script" ] && source "$script"
  done
fi

# Guix Initialization and Setup
if [[ "$USER" != "root" ]]; then
  GUIX_PROFILE="$HOME/.config/guix/current"
  . "$GUIX_PROFILE/etc/profile"
  GUIX_PROFILE="$HOME/.guix-profile"
  . "$GUIX_PROFILE/etc/profile"
  GUIX_PROFILE="/var/guix/profiles/per-user/puppy/guix-profile"
  . "$GUIX_PROFILE/etc/profile"
  source "$GUIX_PROFILE/etc/profile"
fi

# Nix-Shell Variable
export NIXPKGS_ALLOW_UNFREE=1
export NIXPKGS_ALLOW_INSECURE=1

# Initialize Zoxide (A 'cd' Alternative)
eval "$(zoxide init zsh)"

# Rebuild Function that Hides Evaluation Warnings, but keeps Displaying Critical Errors
rebuildOld() {
  doas nixos-rebuild switch --flake /etc/nixos#snowflake "$@"
}
rebuild() {
  doas nixos-rebuild switch --flake /etc/nixos#snowflake "$@" 2> >(grep -vE \
    "^evaluation warning|\
Please migrate to the new structured attribute set format|\
See the module documentation for examples|\
The old string format will be removed|\
This will soon not be possible" >&2)
}
rebuildFirstIteration() {
  doas nixos-rebuild switch --flake /etc/nixos#snowflake "$@" 2> >(grep -v "^evaluation warning" >&2)
}
networkStatus() {
  echo -e "\n -> Current Main Route:"
  ip route get 1.1.1.1
  echo -e "\n -> Default IP Route:"
  ip route show default
  echo -e "\n -> NetworkManager Active Devices:"
  nmcli connection show --active
  echo -e "\n -> Network-Capable Devices:"
  ip a | grep -E "UP|MULTICAST" | sed '/LOOPBACK/d' | sed '/virbr/d' | awk '{print $2}' | sed 's/://g'
}
tmpmacs() {
  tmux new-session -f /etc/nixos/files/config/tmux/user.conf \
                   -D \
                   -s "Temporary" \
                   'TERM=xterm-old nixmacs-client -c -nw -q --eval "(load-file \"\/etc\/nixos\/files\/scripts\/temporary.el\")"' \
                   "$@"
}
