{ inputs, pkgs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  hardware.enableRedistributableFirmware = true;
  boot = {
    # alternative: linuxPackages-cachyos-latest
    kernelPackages = inputs.nix-cachyos-kernel.legacyPackages.${system}.linuxPackages-cachyos-lts;
    kernel.sysctl = {
      "net.core.netdev_max_backlog" = 16384;
      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.default_qdisc" = "fq";
    };
    extraModprobeConfig = ''
      install algif_aead /bin/false
    '';
    blacklistedKernelModules = [
      "nouveau"
    ];
    loader = {
      timeout = 30;
      systemd-boot = {
        enable = false;
      };
      efi = {
        canTouchEfiVariables = false;
      };
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        efiInstallAsRemovable = true;
        theme = inputs.jonabron.packages.${system}.dangerousjungle-grub-theme;
        font = "${pkgs.grub2}/share/grub/unicode.pf2";
        gfxmodeEfi = "1920x1080";
        gfxmodeBios = "1920x1080";
        gfxpayloadEfi = "keep";
        timeoutStyle = "menu";
        configurationLimit = 10;
        extraConfig = ''
          insmod all_video
          set terminal_output gfxterm
          set timeout=30
        '';
      };
    };
  };
}
