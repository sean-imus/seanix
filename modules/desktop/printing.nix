{ config, ... }:
let
  inherit (config.flake.lib) hideDesktopEntries;
in
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      services.printing.enable = true;

      hardware.sane.enable = true;

      environment.systemPackages = [ pkgs.simple-scan ];
    };

  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      xdg.dataFile = hideDesktopEntries pkgs pkgs.cups [ "cups" ];
    };
}
