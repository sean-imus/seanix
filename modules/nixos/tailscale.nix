{ config, ... }:
{
  sops.secrets.tailscale-authkey = {
    sopsFile = ../../secrets/tailscale.yaml;
    key = "authkey";
  };

  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets.tailscale-authkey.path;
    authKeyParameters.ephemeral = false;
    extraUpFlags = [ "--advertise-tags=tag:notebook" ];
    useRoutingFeatures = "client";
    extraSetFlags = [ "--accept-routes" ];
  };
}
