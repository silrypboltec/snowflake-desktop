# Package sets: `pkgs.unstable`, overlays from flake inputs and local overrides.
{ config, inputs, ... }:
{
  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
    inputs.millennium.overlays.default
    inputs.nixified-ai.overlays.comfyui
    inputs.nixified-ai.overlays.models
    inputs.nixified-ai.overlays.fetchers
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        system = prev.stdenv.hostPlatform.system;
        config = {
          allowUnfree = config.nixpkgs.config.allowUnfree or false;
          permittedInsecurePackages = config.nixpkgs.config.permittedInsecurePackages or [ ];
        };
      };
      plan9port-wayland = final.unstable.plan9port-wayland;

      # The Thunar module picks its package from pkgs.xfce.
      xfce = prev.xfce // {
        thunar = prev.xfce.thunar.overrideAttrs (old: {
          configureFlags = (old.configureFlags or [ ]) ++ [ "--disable-wallpaper-plugin" ];
        });
      };
    })
  ];
}
