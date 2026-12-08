{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.rdp-work = {
    networking.networkmanager.ensureProfiles.profiles = {
      rdp-static-eth = {
        connection = {
          id = "rdp-static-eth";
          type = "ethernet";
          interface-name = "enp44s0";
        };
        ipv4 = {
          address = "192.168.200.2/24";
          method = "manual";
          route-metric = 100;
        };
        ipv6 = {
          method = "ignore";
        };
      };
    };

    home-manager.sharedModules = [ homeManager.rdp-work ];
  };

  flake.modules.homeManager.rdp-work =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.freerdp ];

      xdg.desktopEntries.rdp-to-work = {
        name = "RDP Work";
        exec = "xfreerdp /v:192.168.200.1 /u:stietz /p: /d:ENTEX /f /dynamic-resolution /kbd:layout:0x0407,lang:0x0407";
        terminal = false;
      };
    };
}
