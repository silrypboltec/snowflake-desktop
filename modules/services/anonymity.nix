# Overlay networks. All are enabled, but none start at boot (`torstart` alias).
{ lib, ... }:
{
  services.tor = {
    enable = true;
    client = {
      enable = true;
    };
    torsocks = {
      enable = true;
    };
  };

  services.i2pd = {
    enable = true;
    address = "127.0.0.1";
    proto = {
      # Firefox: SOCKS5 127.0.0.1:4447, leave HTTP and HTTPS proxies blank.
      http.enable = true;
      socksProxy.enable = true;
      httpProxy.enable = true;
      sam.enable = true;
    };
  };

  services.yggdrasil = {
    enable = true;
    persistentKeys = false;
    settings.Peers = [
      "tls://n.ygg.yt:443"
      "tls://b.ygg.yt:443"
      "tcp://s-fra-0.sergeysedoy97.ru:65533"
      "tcp://yggdrasil.su:62486"
      "tls://yggdrasil.su:62586"
      "tls://helium.avevad.com:1337"
      "tcp://ygg.mkg20001.io:80"
      "tcp://bode.theender.net:42069"
    ];
  };

  systemd.services = lib.genAttrs [ "tor" "i2pd" "yggdrasil" ] (_: {
    wantedBy = lib.mkForce [ ];
  });
}
