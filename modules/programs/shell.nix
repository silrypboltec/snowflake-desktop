# Login shell is zsh (Oh-My-Zsh); bash is the fallback.
# Shell snippets live in files/config/{zsh,bash}/, aliases in ./aliases.nix.
{ pkgs, ... }:
let
  aliases = import ./aliases.nix;
in
{
  programs = {
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      ohMyZsh = {
        enable = true;
        customPkgs = with pkgs; [
          zsh-f-sy-h
          zsh-autopair
          nix-zsh-completions
        ];
        theme = "";
      };
      shellAliases = aliases.zsh;
      shellInit = builtins.readFile ../../files/config/zsh/shellInit.zsh + ''
        if [ -f ${pkgs.zsh-autopair}/share/zsh/zsh-autopair/zsh-autopair.plugin.zsh ]; then
          source ${pkgs.zsh-autopair}/share/zsh/zsh-autopair/zsh-autopair.plugin.zsh
        fi

        export PATH=~/.npm-packages/bin:$PATH
        export NODE_PATH=~/.npm-packages/lib/node_modules
      '';
      promptInit = builtins.readFile ../../files/config/zsh/promptInit.zsh;
    };
    bash = {
      completion.enable = true;
      enableLsColors = true;
      shellAliases = aliases.bash;
      shellInit = builtins.readFile ../../files/config/bash/shellInit.bash;
      promptInit = builtins.readFile ../../files/config/bash/promptInit.bash;
    };
  };
}
