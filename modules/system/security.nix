{ pkgs, ... }:
let
  # Commands puppy may run through doas without a password.
  noPass = cmd: {
    users = [ "puppy" ];
    noPass = true;
    keepEnv = true;
    cmd = "/run/current-system/sw/bin/${cmd}";
  };
in
{
  services = {
    dbus = {
      packages = [ pkgs.gcr ];
    };
    clamav = {
      updater = {
        enable = true;
      };
    };
  };
  security = {
    sudo = {
      enable = true;
      wheelNeedsPassword = true;
      extraRules = [
        {
          commands = [
            {
              command = "${pkgs.systemd}/bin/reboot";
              options = [ "NOPASSWD" ];
            }
            {
              command = "${pkgs.systemd}/bin/poweroff";
              options = [ "NOPASSWD" ];
            }
          ];
          groups = [ "wheel" ];
        }
      ];
    };
    doas = {
      enable = true;
      wheelNeedsPassword = true;
      extraRules = [
        {
          groups = [ "wheel" ];
          noPass = false;
          keepEnv = true;
          persist = true;
        }
        (noPass "nixos-rebuild")
        (noPass "nix-collect-garbage")
      ];
    };
    polkit = {
      enable = true;
      adminIdentities = [ "unix-user:puppy" ];
    };
  };
  systemd.user.services.polkit-gnome = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };
}
