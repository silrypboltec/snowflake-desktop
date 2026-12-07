{ config, pkgs, lib, inputs, ... }:
{
  services.urbit = {
    enable = true;
    shipName = "silryp-boltec";
    user = "puppy";
    domain = "silrypboltec.link";
    cloudflareApiTokenFile = "/home/puppy/Urbit/cloudflareApiToken";
    sovbus = true;
    httpPort = 8080;
    # amesPort = 34343;
    extraArgs = "--loom 31 --snap-time 25";
  };
}
