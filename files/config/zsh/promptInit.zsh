unset -m EMACSLOADPATH
unalias -m 9
export _prompt_newline=$'\n'
if [[ "$USER" == "root" ]]; then
  if [[ -n "$IN_NIX_SHELL" ]]; then
    PROMPT="  () (nix-shell) (%~)${_prompt_newline}-> "
  elif [[ -n "$GUIX_ENVIRONMENT" ]]; then
    PROMPT="  () (guix-shell) (%~)${_prompt_newline}-> "
  else
    PROMPT='() %~ -> '
  fi
else
  if [[ -n "$IN_NIX_SHELL" ]]; then
    PROMPT="  (nix-shell) (%~)${_prompt_newline}-> "
  elif [[ -n "$GUIX_ENVIRONMENT" ]]; then
    PROMPT="  (guix-shell) (%~)${_prompt_newline}-> "
  else
    PROMPT='(%~) -> '
  fi
fi
