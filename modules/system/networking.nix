{ lib, pkgs, ... }:
let
  # Desktop notification for puppy when a wired or wireless link changes state.
  notify =
    icon:
    ''${pkgs.sudo}/bin/sudo -u "puppy" DISPLAY=":0" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(${pkgs.coreutils}/bin/id -u puppy)/bus" ${pkgs.libnotify}/bin/notify-send "$1" "$1: $2" -i /run/current-system/sw/share/icons/breeze-dark/status/24/${icon}.svg'';
in
{
  networking = {
    hostName = "snowflake";
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
    networkmanager = {
      enable = true;
      settings = {
        connectivity = {
          enabled = true;
          uri = "https://nmcheck.gnome.org/check_network_status.txt";
          interval = 30;
        };
        connection-ethernet = {
          "ipv4.route-metric" = 100;
          "ipv6.route-metric" = 100;
        };
        connection-wifi = {
          "ipv4.route-metric" = 600;
          "ipv6.route-metric" = 600;
        };
      };
      dispatcherScripts = [
        {
          source = pkgs.writeShellScript "connectivityUpdateHook" ''
            if [ "$2" = "up" ] || [ "$2" = "down" ] || [ "$2" = "connectivity-change" ]; then
              case "$1" in
                enp0s31f6|enp*)
                  ${notify "network-wired"}
                  ;;
                wlp4s0u2|wlp*)
                  ${notify "network-wireless-on"}
                  ;;
              esac
            fi
          '';
          type = "basic";
        }
      ];
    };
    firewall = {
      checkReversePath = lib.mkForce false; # required for VPNs like ProtonVPN
    };
  };
  services = {
    resolved = {
      enable = true;
    };
  };
}
