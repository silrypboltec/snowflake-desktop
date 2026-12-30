{ inputs, pkgs, ... }:
{
  hardware = {
    opentabletdriver = {
      enable = true;
    };
    uinput = {
      enable = true;
    };
  };
  boot.kernelModules = [ "uinput" ];
  services = {
    input-remapper = {
      enable = true;
    };
    ratbagd = {
      enable = true; # gaming mice
    };
    hardware.openrgb = {
      enable = true;
      motherboard = "intel";
      server.port = 6742;
    };
    usbmuxd = {
      enable = true; # iPhone
      group = "usbmux";
    };
    printing = {
      enable = true; # CUPS
    };
    udev = {
      packages = [
        pkgs.util-linux
        pkgs.wooting-udev-rules
        inputs.jonabron.packages.${pkgs.stdenv.hostPlatform.system}.ratctl-udevrules
      ];
      extraRules = ''
        # Wacom CTH-480 for OpenTabletDriver (OTD)
        SUBSYSTEM=="hidraw", ATTRS{idVendor}=="056a", ATTRS{idProduct}=="0302", MODE="0666", GROUP="plugdev"
      '';
    };
  };
}
