{ lib, ... }:
{
  services.pulseaudio.enable = false; # PipeWire instead
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
    lowLatency = {
      enable = true;
      quantum = 128; # alternative: 64
      rate = 48000;
    };
  };

  # Text-to-speech, not started at boot.
  services.speechd.enable = true;
  systemd.services.speech-dispatcherd.wantedBy = lib.mkForce [ ];
}
