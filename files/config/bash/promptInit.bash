[[ -v EMACSLOADPATH ]] && unset EMACSLOADPATH
if alias 9 >/dev/null 2>&1; then
  unalias 9
fi
if [[ -n "$IN_NIX_SHELL" ]]; then
  PS1='  (shell) \w '
elif [[ -n "$GUIX_ENVIRONMENT" ]]; then
  PS1='  (shell) \w '
else
  PS1='  \w '
fi
if [ -d "$HOME/.scripts/shell" ]; then
  for script in "$HOME/.scripts/shell"/*; do
    [ -f "$script" ] && source "$script"
  done
fi
