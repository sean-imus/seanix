{
  flake.modules.nixos.desktop.sops.secrets.dropbox-token = {
    sopsFile = ../../secrets/dropbox.yaml;
    key = "token";
    owner = "sean";
  };

  flake.modules.homeManager.desktop =
    { config, osConfig, ... }:
    {
      programs.rclone = {
        enable = true;
        remotes.dropbox = {
          config.type = "dropbox";
          secrets.token = osConfig.sops.secrets.dropbox-token.path;
          mounts."" = {
            enable = true;
            mountPoint = "${config.home.homeDirectory}/Dropbox";
            options = {
              dir-cache-time = "1000h";
              vfs-cache-max-size = "50G";
              vfs-cache-max-age = "720h";
            };
          };
        };
      };
    };
}
