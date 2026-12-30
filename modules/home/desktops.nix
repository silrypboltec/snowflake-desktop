{
  services = {
    copyq = {
      enable = true;
    };
    flameshot = {
      enable = true;
      settings = {
        General = {
          useGrimAdapter = true;
          disabledGrimWarning = true;
          savePath = "/home/puppy/Pictures/screenshots";
          saveAsFileExtension = ".png";
        };
      };
    };
  };
}
