# Home-Manager config for root.
{
  home = {
    username = "root";
    homeDirectory = "/root";
    stateVersion = "25.05";
  };
  nixMacs = {
    enable = true;
    themes = {
      filian = true; # active theme
      installAll = true;
      fuwamoco = false;
      marnie = false;
      gruvbox = false;
      templeos = false;
      guix = false;
      jungle = false;
      jungleVibrant = false;
      cappuccinoNoir = false;
    };
    exwm = {
      enable = false;
    };
    wayland = {
      enable = true;
      separatePackage = true;
    };
  };
}
