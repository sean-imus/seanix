{ config, ... }:
{
  sops.secrets.tailscale-authkey = {
    sopsFile = ../../secrets/tailscale.yaml;
    key = "authkey";
  };

  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets.tailscale-authkey.path;
    useRoutingFeatures = "client";
    extraSetFlags = [ "--accept-routes" ];
  };
}
