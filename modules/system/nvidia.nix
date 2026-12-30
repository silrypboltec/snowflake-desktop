# RTX 3060, proprietary drivers.
{ config, ... }:
{
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    nvidia = {
      open = false; # non-free drivers
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      modesetting = {
        enable = true; # required for Wayland
      };
      powerManagement = {
        enable = true;
        finegrained = false;
      };
      nvidiaSettings = true;
    };
    nvidia-container-toolkit = {
      enable = true;
      mount-nvidia-executables = true;
    };
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  boot = {
    kernelParams = [
      "nvidia-drm.modeset=1"
      "nvidia-drm.fbdev=1"
      "mitigations=off"
      "nmi_watchdog=0"
      "nvidia_modeset.vblank_sem_control=0"
    ];
    initrd.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];
  };
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm"; # not required on 580+ drivers, remove in case of issues
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
  };
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text =
    builtins.toJSON {
      rules = [
        {
          pattern = {
            feature = "procname";
            matches = [ "niri" ];
          };
          profile = "Limit free buffer pool on Wayland compositors";
        }
      ];
      profiles = [
        {
          name = "Limit free buffer pool on Wayland compositors";
          settings = [
            {
              key = "GLVidHeapReuseRatio";
              value = 0;
            }
            {
              key = "GLUseEGL";
              value = 0;
            }
          ];
        }
      ];
    };
}
