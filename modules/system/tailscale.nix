{
  flake.modules.nixos.common =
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
        useRoutingFeatures = "client";
        extraSetFlags = [ "--accept-routes" ];
      };
    };
}
