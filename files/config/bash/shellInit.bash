if alias 9 > /dev/null 2>&1; then
  unalias 9
fi
if [ -d "$HOME/.shell-autoload-functions" ]; then
  for script in "$HOME/.shell-autoload-functions"/*; do
    [ -f "$script" ] && source "$script"
  done
fi

eval "$(zoxide init bash)"
