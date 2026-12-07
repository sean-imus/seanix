{ lib, pkgs, ... }:
let
  hideDesktopEntries = import ../lib/hide-desktop-entries.nix { inherit lib pkgs; };
in
{
  security.wrappers.btop = {
    owner = "root";
    group = "root";
    capabilities = "cap_perfmon+ep";
    source = lib.getExe pkgs.btop;
  };

  home-manager.sharedModules = [
    {
      programs.btop = {
        enable = true;
        settings = {
          update_ms = 1000;
          color_theme = "everforest-dark-medium";
        };
      };

      xdg.dataFile = hideDesktopEntries pkgs.btop [ "btop" ];
    }
  ];
}
