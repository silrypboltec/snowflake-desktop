{ pkgs, ... }:
{
  imports = [
    ./puppy.nix
  ];
  users.defaultUserShell = pkgs.zsh;
}
