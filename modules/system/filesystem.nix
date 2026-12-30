let
  ext4 = uuid: {
    device = "/dev/disk/by-uuid/${uuid}";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
    ];
  };
  bind = device: {
    inherit device;
    fsType = "none";
    options = [
      "bind"
      "nofail"
    ];
  };
  # Bind mounts whose source lives on the /mnt drive.
  bindMnt = device: bind device // { depends = [ "/mnt" ]; };
in
{
  systemd.tmpfiles.rules = [
    "d /extra 0775 puppy users -"
    "d /extra/Files 0775 puppy users -"
    "d /mnt 0775 puppy users -"
    "d /mnt/SteamLibrary 0775 puppy users -"
    "d /run/nvidia-xdriver 0777 root root -"
    "d /mountables 0755 root root -"
    "d /mountables/genesis 0755 root root -"
    "d /mountables/exodus 0755 root root -"
    "d /mountables/leviticus 0755 root root -"
    "d /mountables/deuteronomy 0755 root root -"
    "d /mountables/ezekiel 0755 root root -"
    "d /mnt/Flatpak 0775 puppy users -"
    "d /mnt/Flatpak/app 0775 puppy users -"
    "d /mnt/Flatpak/varLib 0775 puppy users -"
    "d /mnt/Flatpak/localShare 0775 puppy users -"
    "d /mnt/AI/ollama/models 0755 puppy users -"
  ];
  fileSystems = {
    "/mnt" = ext4 "a30aac38-dff9-45ca-9719-d8455016d774";
    "/extra" = ext4 "f506870d-1913-4368-80ec-3f0af6103e99";
    # Flatpak
    "/var/lib/flatpak" = bindMnt "/mnt/Flatpak/varLib";
    "/home/puppy/.var/app" = bindMnt "/mnt/Flatpak/app";
    "/home/puppy/.local/share/flatpak" = bindMnt "/mnt/Flatpak/localShare";
    # Waydroid
    "/home/puppy/.local/share/waydroid" = bind "/mnt/Waydroid";
  };
}
